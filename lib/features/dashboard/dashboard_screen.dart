import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../location/control_room_link.dart';
import '../../widgets/open_qr.dart';

import '../../app/providers.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/verify_button.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final now = ref.watch(nowProvider);
    final labels = ref.watch(labelsProvider);
    final config = ref.watch(configProvider);
    final recs = ref.watch(recsProvider);
    final matches = ref.watch(candidatesProvider);

    final stored = recs.where((r) => r.status == RecStatus.stored).toList();
    final people = stored.where((r) => r.isPerson).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    final returned = recs.where(
      (r) =>
          r.status == RecStatus.returned &&
          r.hand != null &&
          now.difference(r.hand!.at) < const Duration(hours: 24),
    );

    return AppPage(
      tab: AppTab.dash,
      child: Gapped(
        gap: 12,
        children: [
          Row(
            children: [
              Expanded(child: PageTitle(l.centreOverview)),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: () => openControlRoom(context),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(l.controlRoom),
              ),
            ],
          ),
          KpCard(
            child: AutoGrid(
              minWidth: 96,
              gap: 8,
              children: [
                _Stat(
                  people.length,
                  l.statWaiting,
                  Icons.groups_outlined,
                  color: people.isEmpty ? context.kp.ganga : context.kp.red,
                ),
                _Stat(
                  stored.length - people.length,
                  l.statItems,
                  Icons.inventory_2_outlined,
                  color: context.kp.saffronInk,
                ),
                _Stat(
                  recs.where((r) => r.status == RecStatus.open).length,
                  l.statOpen,
                  Icons.assignment_outlined,
                  color: context.kp.ganga,
                ),
                _Stat(
                  matches.length,
                  l.statMatches,
                  Icons.compare_arrows_rounded,
                  color: context.kp.ganga,
                ),
                _Stat(
                  returned.length,
                  l.statReturned,
                  Icons.task_alt_rounded,
                  color: context.kp.ok,
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                onPressed: () => context.go(AppTab.found.path),
                icon: const Icon(Icons.add_box_outlined),
                label: Text(l.tabFound),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(AppTab.lost.path),
                icon: const Icon(Icons.note_add_outlined),
                label: Text(l.tabLost),
              ),
            ],
          ),
          AutoGrid(
            children: [
              KpCard(
                child: Gapped(
                  children: [
                    Text(l.dashWaitingTitle, style: context.text.titleLarge),
                    if (people.isEmpty) Muted(l.dashWaitingEmpty),
                    for (final r in people)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 48,
                        onTap: () => context.push(recordPath(r.id)),
                        title: Text(
                          labels.title(r),
                          style: context.text.titleSmall,
                        ),
                        subtitle: Text(
                          '${labels.kendra(r.kendra)} · ${l.waitingSince(labels.ago(r.time, now))}',
                          style: context.text.bodySmall!.copyWith(
                            color: now.difference(r.time) > config.urgentAfter
                                ? context.kp.red
                                : context.kp.mute,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 20),
                      ),
                  ],
                ),
              ),
              KpCard(
                child: Gapped(
                  children: [
                    Text(l.dashMatchesTitle, style: context.text.titleLarge),
                    if (matches.isEmpty) Muted(l.dashMatchesEmpty),
                    for (final m in matches.take(4))
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${m.score.value}% · ${labels.title(m.found)}',
                                  style: context.text.titleSmall,
                                ),
                                Muted('${m.lost.id} ↔ ${m.found.id}'),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          VerifyButton(m),
                        ],
                      ),
                  ],
                ),
              ),
              const KpCard(child: _PerKendra()),
            ],
          ),
          ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            title: Text(l.handoverProcess, style: context.text.titleSmall),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: const [_Flow()],
          ),
        ],
      ),
    );
  }
}

/// मिला → दर्ज → मिलान → सत्यापन → सौंपा
class _Flow extends StatelessWidget {
  const _Flow();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.kp;
    final steps = [
      l.flowFound,
      l.flowTagged,
      l.flowMatched,
      l.flowVerified,
      l.flowReturned,
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, s) in steps.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: c.card,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(s, style: context.text.labelMedium),
              ),
              if (i < steps.length - 1)
                Icon(Icons.arrow_forward, size: 18, color: c.saffron),
            ],
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.count, this.label, this.icon, {required this.color});

  final int count;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$count',
                style: context.text.headlineSmall!.copyWith(color: color),
              ),
            ),
          ],
        ),
        Text(label, style: context.text.bodySmall),
      ],
    ),
  );
}

/// Bars: how much each kendra is keeping right now.
class _PerKendra extends ConsumerWidget {
  const _PerKendra();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kp;
    final labels = ref.watch(labelsProvider);
    final kendras = ref.watch(kendrasProvider).all;
    final counts = <String, int>{};
    for (final r in ref.watch(recsProvider)) {
      if (r.status == RecStatus.stored) {
        counts.update(r.kendra, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final most = counts.values.fold(1, max);
    return Gapped(
      gap: 8,
      children: [
        Text(context.l.dashPerKendraTitle, style: context.text.titleLarge),
        for (final k in kendras)
          MergeSemantics(
            child: Row(
              spacing: 10,
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    labels.kendraName(k),
                    style: context.text.labelMedium,
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: (counts[k.id] ?? 0) / most,
                        minHeight: 12,
                        color: c.saffron,
                        backgroundColor: c.soft,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 24,
                  child: Text('${counts[k.id] ?? 0}', textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
        Muted(context.l.dashPerKendraNote(kendras.length)),
      ],
    );
  }
}
