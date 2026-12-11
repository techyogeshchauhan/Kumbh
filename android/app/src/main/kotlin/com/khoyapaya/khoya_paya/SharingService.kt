package com.khoyapaya.khoya_paya

import android.Manifest
import android.annotation.SuppressLint
import android.app.*
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.os.*
import com.google.android.gms.location.*
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicReference

/** A user-started, bounded session. Only the newest untransmitted fix is kept in RAM. */
class SharingService : Service() {
    companion object {
        const val STOP = "com.khoyapaya.khoya_paya.STOP"
        private const val CHANNEL = "yatri_location"
        private const val NOTIFICATION = 2701
        private const val REVOKE_JOB_ID = 2702
        private val io = Executors.newSingleThreadExecutor()
        @Volatile var status: Map<String, Any> = mapOf("state" to "off")
        private fun prefs(c: Context) = c.getSharedPreferences("location_session", Context.MODE_PRIVATE)

        fun hasPendingRevocation(c: Context): Boolean =
            prefs(c).contains("token") || AccountStorage(c).readValue("share") != null

        private fun request(base: String, path: String, method: String, token: String, body: JSONObject? = null): JSONObject {
            val cleanBase = base.trimEnd('/')
            val connection = URL("$cleanBase/api/sharing$path").openConnection() as HttpURLConnection
            try {
                connection.requestMethod = method
                connection.instanceFollowRedirects = false
                connection.connectTimeout = 4000
                connection.readTimeout = 4000
                if (token.isNotEmpty()) connection.setRequestProperty("Authorization", "Bearer " + token)
                if (body != null) {
                    connection.doOutput = true
                    connection.setRequestProperty("Content-Type", "application/json")
                    connection.outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
                }
                val code = connection.responseCode
                if (code !in 200..299) throw ApiError(code)
                return JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
            } finally { connection.disconnect() }
        }

        private class ApiError(val code: Int) : Exception()
        private fun revoke(c: Context): Boolean {
            val store = prefs(c)
            val secure = AccountStorage(c)
            val token = secure.readValue("share") ?: store.getString("token", null) ?: return true
            try {
                if (System.currentTimeMillis() < store.getLong("expires", 0))
                    request(store.getString("base", "")!!, "", "DELETE", token)
                store.edit().clear().commit()
                secure.writeValue("share", null)
                return true
            } catch (_: Exception) { return false }
        }

        fun scheduleRevocation(c: Context) {
            val scheduler = c.getSystemService(JobScheduler::class.java)
            if (scheduler.getPendingJob(REVOKE_JOB_ID) == null)
                scheduler.schedule(JobInfo.Builder(REVOKE_JOB_ID, ComponentName(c, RevokeSharingJob::class.java))
                    .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY).build())
        }

        private fun cancelRevocation(c: Context) {
            c.getSystemService(JobScheduler::class.java).cancel(REVOKE_JOB_ID)
        }

        fun retryStopped(c: Context, completed: ((Boolean) -> Unit)? = null) {
            io.execute {
                val stopped = status["state"] in listOf("off", "ended", "error")
                val ok = !stopped || revoke(c)
                if (ok) cancelRevocation(c) else if (completed == null) scheduleRevocation(c)
                completed?.invoke(ok)
            }
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private val latest = AtomicReference<Location?>()
    private val client by lazy { LocationServices.getFusedLocationProviderClient(this) }
    @Volatile private var ended = false
    private var started = false
    private var base = ""
    private var token = ""
    private var code = ""
    private var expires = 0L
    private var sequence = 0
    private var lastAccepted: Location? = null
    private var lastHeartbeat = 0L
    private var hindi = true
    private val callback = object : LocationCallback() {
        override fun onLocationResult(result: LocationResult) {
            if (!ended) latest.set(result.lastLocation)
        }
    }

    private fun notification(): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        val title = if (hindi) "लाइव स्थान साझा हो रहा है" else "Live location sharing is on"
        if (Build.VERSION.SDK_INT >= 26)
            manager.createNotificationChannel(NotificationChannel(CHANNEL, title, NotificationManager.IMPORTANCE_LOW))
        val flags = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        val stop = PendingIntent.getService(this, 1, Intent(this, SharingService::class.java).setAction(STOP), flags)
        val open = PendingIntent.getActivity(this, 2, Intent(this, MainActivity::class.java), flags)
        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, CHANNEL) else Notification.Builder(this)
        return b.setSmallIcon(android.R.drawable.ic_menu_mylocation).setContentTitle(title)
            .setContentText(code).setContentIntent(open).setOngoing(true)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, if (hindi) "बंद करें" else "Stop sharing", stop).build()
    }

    override fun onBind(intent: Intent?) = null

    @SuppressLint("MissingPermission")
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == STOP || intent == null) {
            finish("off")
            return START_NOT_STICKY
        }
        if (started) return START_NOT_STICKY
        started = true
        base = intent.getStringExtra("base") ?: ""
        hindi = intent.getBooleanExtra("hindi", true)
        status = mapOf("state" to "starting")
        try {
            startForeground(NOTIFICATION, notification())
            val fine = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
            val coarse = checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
            if (!fine && !coarse) throw SecurityException()
            val req = LocationRequest.Builder(Priority.PRIORITY_HIGH_ACCURACY, 8000)
                .setMinUpdateIntervalMillis(5000).setMaxUpdateAgeMillis(0).build()
            client.requestLocationUpdates(req, callback, Looper.getMainLooper()).addOnFailureListener { finish("error") }
            io.execute {
                try {
                    val store = prefs(this)
                    val prevBase = store.getString("base", null)
                    if (!revoke(this)) {
                        if (prevBase == null || prevBase == base) throw IllegalStateException()
                        store.edit().clear().commit()
                    }
                    if (ended) throw IllegalStateException()
                    val granted = intent.getStringExtra("grant")
                    val result = if (granted == null) request(base, "", "POST", "") else JSONObject()
                        .put("token", granted)
                        .put("code", intent.getStringExtra("code"))
                        .put("expires", intent.getDoubleExtra("expires", 0.0))
                    token = result.getString("token")
                    code = result.getString("code")
                    expires = (1000 * result.getDouble("expires")).toLong()
                    store.edit().putString("base", base).putLong("expires", expires).commit()
                    AccountStorage(this).writeValue("share", token)
                    if (ended) {
                        if (!revoke(this)) scheduleRevocation(this)
                        return@execute
                    }
                    cancelRevocation(this)
                    main.post {
                        if (!ended) {
                            status = mapOf("state" to "waiting", "code" to code, "expires" to expires)
                            getSystemService(NotificationManager::class.java).notify(NOTIFICATION, notification())
                            tick.run()
                        }
                    }
                } catch (_: Exception) { main.post { finish("error") } }
            }
        } catch (_: Exception) { finish("error") }
        return START_NOT_STICKY
    }

    private val tick = object : Runnable {
        override fun run() {
            if (ended) return
            if (System.currentTimeMillis() >= expires) { finish("ended"); return }
            io.execute {
                val state = try { transmit() } catch (e: ApiError) {
                    if (e.code == 401 || e.code == 403 || e.code == 410) {
                        main.post { finish("ended") }
                        return@execute
                    }
                    "delayed"
                } catch (_: Exception) { "delayed" }
                main.post {
                    if (!ended) {
                        status = mapOf("state" to state, "code" to code, "expires" to expires)
                        main.postDelayed(this, 5000)
                    }
                }
            }
        }
    }

    private fun transmit(): String {
        if (ended) return "off"
        val now = System.currentTimeMillis()
        val point = latest.getAndSet(null)
        val previous = lastAccepted
        if (point != null && point.hasAccuracy() && point.accuracy > 0 && point.accuracy <= 150f &&
            now - point.time in -15000L..60000L &&
            (previous == null || point.time > previous.time)) {
            // Retain the displayed coordinate during stationary jitter, with a conservative error radius.
            val stay = previous != null && previous.distanceTo(point) < minOf(previous.accuracy, point.accuracy, 12f)
            val coordinate = if (stay) previous!! else point
            val body = JSONObject().put("lat", coordinate.latitude).put("lng", coordinate.longitude)
                .put("accuracy", point.accuracy + coordinate.distanceTo(point)).put("captured", point.time / 1000.0)
                .put("sequence", ++sequence)
            request(base, "/fix", "PUT", token, body)
            lastAccepted = Location(point).apply { latitude = coordinate.latitude; longitude = coordinate.longitude }
            lastHeartbeat = now
        } else if (now - lastHeartbeat >= 30000) {
            request(base, "/heartbeat", "POST", token)
            lastHeartbeat = now
        }
        return if (lastAccepted == null || now - lastAccepted!!.time >= 60000) "waiting" else "live"
    }

    private fun finish(state: String) {
        if (ended) return
        ended = true
        latest.set(null)
        main.removeCallbacksAndMessages(null)
        if (started) client.removeLocationUpdates(callback)
        status = mapOf("state" to state)
        if (hasPendingRevocation(this)) {
            scheduleRevocation(this)
            io.execute { if (revoke(this)) cancelRevocation(this) }
        }
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        finish("off")
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() { finish("off"); super.onDestroy() }
}

class RevokeSharingJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        SharingService.retryStopped(this) { success -> jobFinished(params, !success) }
        return true
    }
    override fun onStopJob(params: JobParameters): Boolean = true
}
