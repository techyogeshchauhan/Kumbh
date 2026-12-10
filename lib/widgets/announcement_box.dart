import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../app/providers.dart';
import '../app/theme.dart';
import '../domain/models.dart';
import 'common.dart';

/// Ready-made text for the loudspeaker desk.
class AnnouncementBox extends ConsumerWidget {
  const AnnouncementBox(this.rec, {super.key});

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final text = ref.watch(labelsProvider).announcement(rec);
    return ToneBox(
      child: Gapped(
        gap: 8,
        children: [
          Text(l.paTitle, style: context.text.titleSmall),
          SelectableText(text),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) toast(context, l.copied);
                },
                icon: const Icon(Icons.copy_outlined),
                label: Text(l.paCopy),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    SharePlus.instance.share(ShareParams(text: text)),
                icon: const Icon(Icons.share_outlined),
                label: Text(l.paShare),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
