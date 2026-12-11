import 'package:flutter/services.dart';

import 'service.dart';

const sharingChannel = MethodChannel('kumbh/sharing');

Future<void> startDeviceSharing({
  required bool hindi,
  required bool named,
  String? token,
}) async {
  final grant = named
      ? await RoomApi.call('sharing', method: 'POST', token: token, data: {})
      : null;
  try {
    await sharingChannel.invokeMethod<void>('start', {
      'base': RoomApi.root,
      'hindi': hindi,
      if (grant != null) ...{
        'grant': grant['token'],
        'code': grant['code'],
        'expires': (grant['expires'] as num).toDouble(),
      },
    });
  } catch (_) {
    if (grant != null) {
      await RoomApi.call(
        'sharing',
        method: 'DELETE',
        token: grant['token'] as String,
      );
    }
    rethrow;
  }
}
