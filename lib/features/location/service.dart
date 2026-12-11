import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../app/providers.dart';
import '../../domain/kendras.dart';

typedef Json = Map<String, dynamic>;

class ServiceError implements Exception {
  ServiceError(this.status);
  final int status;
}

class RoomApi {
  static Uri get base {
    const configured = String.fromEnvironment('KUMBH_API_URL');
    if (configured.isNotEmpty) return Uri.parse(configured);
    return kIsWeb
        ? Uri.parse(Uri.base.origin)
        : Uri.parse('http://127.0.0.1:8787');
  }

  static String get root => base.toString().replaceAll(RegExp(r'/+$'), '');

  static Uri uri(String path) => Uri.parse('$root/api/$path');

  static Future<Json> call(
    String path, {
    String method = 'GET',
    String? token,
    Json? data,
  }) async {
    final client = http.Client();
    try {
      final request = http.Request(method, uri(path));
      if (method != 'GET') request.headers['X-Kumbh-Request'] = '1';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (data != null) {
        request.headers['Content-Type'] = 'application/json';
        request.bodyBytes = utf8.encode(jsonEncode(data));
      }
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode ~/ 100 != 2) {
        throw ServiceError(response.statusCode);
      }
      return jsonDecode(utf8.decode(response.bodyBytes)) as Json;
    } finally {
      client.close();
    }
  }
}

class Entrance {
  Entrance(this.data);
  factory Entrance.sample(Kendra k) => Entrance({
    'id': k.id,
    'name': k.name,
    'nameEn': k.nameEn,
    'lat': k.lat,
    'lng': k.lng,
    'verified': false,
    'open': true,
  });
  final Json data;
  String get id => data['id'] as String;
  String name(bool hi) => data[hi ? 'name' : 'nameEn'] as String;
  String landmark(bool hi) =>
      data[hi ? 'landmark' : 'landmarkEn'] as String? ?? '';
  bool get verified => data['verified'] == true;
  bool get open => data['open'] == true;
  LatLng get point => positionOf(data);
}

LatLng positionOf(Json data) =>
    LatLng((data['lat'] as num).toDouble(), (data['lng'] as num).toDouble());
List<Json> objects(Object? data) => (data as List? ?? []).cast<Json>();
DateTime localTime(num seconds) =>
    DateTime.fromMillisecondsSinceEpoch((seconds * 1000).round());
String clockTime(DateTime t) => [
  t.hour,
  t.minute,
  t.second,
].map((n) => n.toString().padLeft(2, '0')).join(':');

class CentreDirectory {
  CentreDirectory(
    this.centres,
    this.nodes, {
    this.online = false,
    this.sample = false,
    String? signature,
  }) : signature =
           signature ??
           jsonEncode({
             'kendras': [for (final c in centres) c.data],
             'nodes': nodes,
           });

  factory CentreDirectory.from(
    Json json, {
    bool online = true,
    String? signature,
  }) => CentreDirectory(
    objects(json['kendras']).map(Entrance.new).toList(),
    objects(json['nodes']),
    online: online,
    signature: signature,
  );

  final List<Entrance> centres;
  final List<Json> nodes;
  final bool online, sample;
  final String signature;

  @override
  bool operator ==(Object other) =>
      other is CentreDirectory &&
      other.online == online &&
      other.sample == sample &&
      other.signature == signature;

  @override
  int get hashCode => Object.hash(online, sample, signature);
}

const directoryLatestKey = 'control.directory.latest';

final directoryProvider = StreamProvider.autoDispose<CentreDirectory>((
  ref,
) async* {
  final repo = ref.read(repoProvider);
  var active = true;
  ref.onDispose(() => active = false);
  final cacheKey = 'control.directory.${RoomApi.root}';
  final fallback = CentreDirectory(
    repo.config.kendras.all.map(Entrance.sample).toList(),
    [],
    sample: true,
  );
  CentreDirectory cache = fallback;
  final saved = await repo.db.setting(cacheKey);
  if (saved != null) {
    try {
      cache = CentreDirectory.from(
        jsonDecode(saved) as Json,
        online: false,
        signature: saved,
      );
    } on FormatException {
      /* Use the bundled directory. */
    }
  }
  CentreDirectory? lastYielded = cache;
  yield cache;
  while (active) {
    try {
      final response = await RoomApi.call('directory');
      if (!active) return;
      final encoded = jsonEncode(response);
      cache = CentreDirectory.from(response, signature: encoded);
      await repo.db.putSetting(cacheKey, encoded);
      await repo.db.putSetting(directoryLatestKey, encoded);
      repo.applyDirectoryJson(response);
      if (cache != lastYielded) {
        lastYielded = cache;
        yield cache;
      }
    } catch (_) {
      if (!active) return;
      final offline = CentreDirectory(
        cache.centres,
        cache.nodes,
        sample: cache.sample,
        signature: cache.signature,
      );
      if (offline != lastYielded) {
        lastYielded = offline;
        yield offline;
      }
    }
    await Future<void>.delayed(const Duration(seconds: 15));
  }
});
