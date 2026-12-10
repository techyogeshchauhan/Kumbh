import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/matching.dart';
import '../../domain/models.dart';
import '../../domain/public_view.dart';
import '../../widgets/announcement_box.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/rec_form.dart';
import '../../widgets/record_card.dart';
import '../../widgets/verify_button.dart';

/// "खोया" report, for staff ([AppTab.lost]) and pilgrims ([AppTab.preport]).
class LostScreen extends ConsumerStatefulWidget {
  const LostScreen({super.key, required this.tab});

  final AppTab tab;

  @override
  ConsumerState<LostScreen> createState() => _LostScreenState();
}

class _LostScreenState extends ConsumerState<LostScreen> {
  Rec? _saved;
  int _entry = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final isPublic = widget.tab.role == Role.public;
    return AppPage(
      tab: widget.tab,
      child: Builder(
        builder: (context) => AutoGrid(
          minWidth: 340,
          children: [
            if (_saved != null)
              _Saved(
                rec: _saved!,
                isPublic: isPublic,
                onNext: () => setState(() => _saved = null),
              ),
            Gapped(
              children: [
                PageTitle(
                  isPublic ? l.lostTitlePublic : l.lostTitleStaff,
                  intro: l.lostIntro,
                ),
                RecForm(
                  key: ValueKey(_entry),
                  kind: RecKind.lost,
                  kendra: isPublic
                      ? webKendra
                      : ref.watch(sessionProvider).kendraId,
                  onSaved: (rec, _) {
                    setState(() {
                      _saved = rec;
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

class _Saved extends ConsumerWidget {
  const _Saved({
    required this.rec,
    required this.isPublic,
    required this.onNext,
  });

  final Rec rec;
  final bool isPublic;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final matches = MatchEngine(
      ref.watch(kendrasProvider),
    ).candidatesFor(rec, ref.watch(recsProvider));
    return KpCard(
      child: Gapped(
        children: [
          Text(l.lostSaved(rec.id), style: context.text.titleLarge),
          Text(l.lostSmsSent(rec.name)),
          if (matches.isEmpty)
            Muted(l.lostNoMatches)
          else ...[
            ToneBox(
              tone: BoxTone.ok,
              child: Text(
                l.lostHasMatches(matches.length),
                style: context.text.titleSmall,
              ),
            ),
            for (final m in matches.take(3)) ...[
              if (isPublic)
                PublicFoundView(PublicFound.of(m.found)!)
              else
                RecordView(m.found),
              // The reasons quote words from the staff-only notes on a found
              // person, so pilgrims do not get them.
              if (!isPublic) ScoreBar(m.score, action: VerifyButton(m)),
            ],
          ],
          if (rec.isPerson) AnnouncementBox(rec),
          OutlinedButton(onPressed: onNext, child: Text(l.newReport)),
        ],
      ),
    );
  }
}
