import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/tabs.dart';
import '../../domain/matching.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/record_card.dart';
import '../../widgets/verify_button.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final byReport = <String, List<MatchPair>>{};
    for (final m in ref.watch(candidatesProvider)) {
      byReport.putIfAbsent(m.lost.id, () => []).add(m);
    }
    return AppPage(
      tab: AppTab.match,
      child: Gapped(
        children: [
          PageTitle(l.matchTitle, intro: l.matchIntro),
          if (byReport.isEmpty) Muted(l.matchEmpty),
          AutoGrid(
            children: [
              for (final group in byReport.values)
                KpCard(
                  child: Gapped(
                    gap: 10,
                    children: [
                      Muted(l.matchLost),
                      RecordView(group.first.lost),
                      for (final m in group) ...[
                        const Divider(height: 12),
                        Muted(l.matchFound),
                        RecordView(m.found),
                        ScoreBar(
                          m.score,
                          action: VerifyButton(m, primary: true),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
