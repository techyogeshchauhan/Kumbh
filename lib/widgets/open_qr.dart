import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../app/tabs.dart';
import '../domain/qr_payload.dart';

const scanPath = '/staff/scan';

String recordPath(String id) => '/staff/rec/$id';

/// Opens the camera and then whatever the code points to: the record of a tag
/// or receipt, or the child behind a band.
Future<void> scanAndOpen(BuildContext context) async {
  final code = await context.push<QrPayload>(scanPath);
  if (code == null || !context.mounted) return;
  switch (code.kind) {
    case QrKind.band:
      context.go('${AppTab.band.path}?token=${code.value}');
    case QrKind.record || QrKind.receipt:
      context.push(recordPath(code.value));
  }
}
