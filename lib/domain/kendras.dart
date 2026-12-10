import 'dart:math';

class Kendra {
  const Kendra({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String name;
  final String nameEn;
  final double lat;
  final double lng;
}

class KendraDirectory {
  KendraDirectory(this.all) : _byId = {for (final k in all) k.id: k};

  final List<Kendra> all;
  final Map<String, Kendra> _byId;

  Kendra? operator [](String id) => _byId[id];

  /// Haversine distance, or 99 km when either place is unknown.
  double distanceKm(String a, String b) {
    final from = _byId[a];
    final to = _byId[b];
    if (from == null || to == null) return 99;
    double rad(double deg) => deg * pi / 180;
    final x =
        pow(sin(rad(to.lat - from.lat) / 2), 2) +
        cos(rad(from.lat)) *
            cos(rad(to.lat)) *
            pow(sin(rad(to.lng - from.lng) / 2), 2);
    return 2 * 6371 * asin(sqrt(x));
  }
}

/// Settings the mela administration decides. Edit `assets/config/app_config.json`.
class AppConfig {
  const AppConfig({
    required this.kendras,
    required this.unclaimedAfter,
    required this.urgentAfter,
  });

  factory AppConfig.fromJson(Map<String, dynamic> j) => AppConfig(
    kendras: KendraDirectory([
      for (final k in (j['kendras'] as List).cast<Map<String, dynamic>>())
        Kendra(
          id: k['id'] as String,
          name: k['name'] as String,
          nameEn: k['nameEn'] as String,
          lat: (k['lat'] as num).toDouble(),
          lng: (k['lng'] as num).toDouble(),
        ),
    ]),
    unclaimedAfter: Duration(days: j['unclaimedDays'] as int),
    urgentAfter: Duration(minutes: j['urgentWaitMinutes'] as int),
  );

  final KendraDirectory kendras;

  /// Found items older than this can be sent to the police malkhana.
  final Duration unclaimedAfter;

  /// People waiting longer than this are shown in red.
  final Duration urgentAfter;
}
