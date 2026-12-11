import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../location/service.dart';

class AccountIdentity {
  AccountIdentity(Json value)
    : id = value['id'] as String,
      name = value['displayName'] as String,
      role = value['role'] as String,
      assignments = (value['assignments'] as List).cast<String>().toSet(),
      kendraCases = value['kendraCases'] == true;

  final String id;
  final String name;
  final String role;
  final Set<String> assignments;
  final bool kendraCases;
}

class AccountApi {
  static const storage = MethodChannel('kumbh/account');
  static bool get canRemember =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static String get client => kIsWeb ? 'web' : 'mobile';

  static Future<Json> post(String path, Json body) =>
      RoomApi.call('auth/$path', method: 'POST', data: body);

  static Future<String?> rememberedToken() async {
    if (!canRemember) return null;
    return storage.invokeMethod<String>('read');
  }

  static Future<void> remember(String? token) async {
    if (canRemember) await storage.invokeMethod<void>('write', token);
  }
}
