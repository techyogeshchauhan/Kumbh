import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../domain/qr_payload.dart';
import '../../widgets/announcement_box.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/qr_tag.dart';
import '../../widgets/rec_form.dart';

class FoundScreen extends ConsumerStatefulWidget {
  const FoundScreen({super.key, this.prefill});

  final PersonPrefill? prefill;

  @override
  ConsumerState<FoundScreen> createState() => _FoundScreenState();
}

class _FoundScreenState extends ConsumerState<FoundScreen> {
  (Rec, int)? _saved;
  int _entry = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final saved = _saved;
    return AppPage(
      tab: AppTab.found,
      child: Builder(
        builder: (context) => AutoGrid(
          minWidth: 340,
          children: [
            if (saved != null)
              _Saved(
                rec: saved.$1,
                told: saved.$2,
                onNext: () => setState(() => _saved = null),
              ),
            Gapped(
              children: [
                PageTitle(l.foundTitle, intro: l.foundIntro),
                RecForm(
                  // A new key empties the form for the next entry.
                  key: ValueKey(_entry),
                  kind: RecKind.found,
                  kendra: ref.watch(sessionProvider).kendraId,
                  prefill: _entry == 0 ? widget.prefill : null,
                  onSaved: (rec, told) {
                    setState(() {
                      _saved = (rec, told);
                      _entry++;
                    });
                    AppPage.scrollToTop(context);
                    toast(context, l.savedToast(rec.id));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tag to print, rack number or announcement, and whether a report matched.
class _Saved extends ConsumerWidget {
  const _Saved({required this.rec, required this.told, required this.onNext});

  final Rec rec;
  final int told;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return KpCard(
      child: Gapped(
        children: [
          Text(l.foundSaved, style: context.text.titleLarge),
          FoundTag(rec),
          if (rec.isPerson) AnnouncementBox(rec) else Muted(l.foundTagNote),
          if (told > 0)
            ToneBox(
              tone: BoxTone.ok,
              child: Gapped(
                gap: 8,
                children: [
                  Text(l.foundMatched(told)),
                  OutlinedButton(
                    onPressed: () => context.go(AppTab.match.path),
                    child: Text(l.seeMatches),
                  ),
                ],
              ),
            ),
          OutlinedButton(onPressed: onNext, child: Text(l.nextEntry)),
        ],
      ),
    );
  }
}

/// The QR slip that goes on a found item.
class FoundTag extends ConsumerWidget {
  const FoundTag(this.rec, {super.key});

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = ref.watch(labelsProvider);
    return QrTag(
      code: QrPayload.record(rec.id),
      heading: rec.id,
      lines: [
        labels.title(rec),
        if (rec.rack != null) context.l.foundPutOnRack(labels.rack(rec.rack!)),
        '${labels.kendra(rec.kendra)} · ${labels.time(rec.time)}',
      ],
    );
  }
}
