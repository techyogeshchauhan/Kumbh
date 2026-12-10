import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/common.dart';
import 'service.dart';

Future<void> openControlRoom(BuildContext context) async {
  final url = RoomApi.page('admin').replace(
    queryParameters: {'lang': Localizations.localeOf(context).languageCode},
  );
  try {
    final opened = await launchUrl(
      url,
      webOnlyWindowName: '_self',
      mode: LaunchMode.externalApplication,
    );
    if (opened) return;
  } catch (_) {
    /* Show the service address when the browser is unavailable. */
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: SelectableText(url.toString())));
  }
}

/// Keeps old bookmarks inside the pilgrim app usable.
class ControlRoomLinkScreen extends StatelessWidget {
  const ControlRoomLinkScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l.controlRoom)),
    body: Center(
      child: FilledButton.icon(
        onPressed: () => openControlRoom(context),
        icon: const Icon(Icons.open_in_browser),
        label: Text(context.l.controlRoom),
      ),
    ),
  );
}
