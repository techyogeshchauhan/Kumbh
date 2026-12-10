import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/announcement_box.dart';
import '../../widgets/common.dart';
import '../../widgets/record_card.dart';
import '../../widgets/sub_page.dart';
import '../../widgets/verify_button.dart';
import '../found/found_screen.dart';
import '../verify/receipt.dart';
import 'register_screen.dart';

/// One record in full: where scanning a tag or a receipt leads. Staff only.
class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final recs = ref.watch(recsStreamProvider).value;
    final rec = recs?.where((r) => r.id == id).firstOrNull;
    return SubPage(
      title: l.recordTitle,
      child: switch (rec) {
        null when recs == null => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        ),
        null => ToneBox(tone: BoxTone.warn, child: Text(l.recordNotFound(id))),
        final r => _Details(r),
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.rec);

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final matches = ref
        .watch(candidatesProvider)
        .where((m) => m.lost.id == rec.id || m.found.id == rec.id)
        .toList();
    return Gapped(
      children: [
        KpCard(
          child: Gapped(
            children: [
              RecordView(rec),
              if (rec.isFound && !rec.isPerson)
                Labeled(label: l.recordSecret, child: SecretMark(rec.secret)),
              ThanaButton(rec),
            ],
          ),
        ),
        if (rec.status == RecStatus.returned)
          Receipt(rec)
        else if (rec.status == RecStatus.stored)
          FoundTag(rec),
        if (matches.isNotEmpty)
          KpCard(
            child: Gapped(
              children: [
                Text(l.recordCandidates, style: context.text.titleLarge),
                for (final m in matches) ...[
                  RecordView(rec.isFound ? m.lost : m.found),
                  ScoreBar(m.score, action: VerifyButton(m)),
                ],
              ],
            ),
          ),
        if (rec.isPerson &&
            (rec.status == RecStatus.stored || rec.status == RecStatus.open))
          AnnouncementBox(rec),
      ],
    );
  }
}
