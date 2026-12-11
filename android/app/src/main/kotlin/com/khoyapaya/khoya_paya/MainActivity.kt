package com.khoyapaya.khoya_paya

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        SharingService.retryStopped(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kumbh/account").setMethodCallHandler { call, result ->
            val storage = AccountStorage(this)
            try {
                when (call.method) {
                    "read" -> result.success(storage.read())
                    "write" -> { storage.write(call.arguments as? String); result.success(null) }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                result.error("account_storage", "Unable to access secure session storage", null)
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kumbh/sharing").setMethodCallHandler { call, result ->
            when (call.method) {
                "notifications" -> {
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        if (pending != null) { result.success(false); return@setMethodCallHandler }
                        pending = result
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 2701)
                    } else result.success(true)
                }
                "start" -> {
                    val intent = Intent(this, SharingService::class.java)
                        .putExtra("base", call.argument<String>("base"))
                        .putExtra("hindi", call.argument<Boolean>("hindi") ?: true)
                        .putExtra("grant", call.argument<String>("grant"))
                        .putExtra("code", call.argument<String>("code"))
                        .putExtra("expires", call.argument<Double>("expires") ?: 0.0)
                    if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent) else startService(intent)
                    result.success(null)
                }
                "stop" -> { stopService(Intent(this, SharingService::class.java)); result.success(null) }
                "status" -> {
            if (SharingService.hasPendingRevocation(this)) SharingService.retryStopped(this)
            result.success(SharingService.status)
        }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 2701) {
            pending?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            pending = null
        }
    }
}
