import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/matching.dart';
import '../../domain/models.dart';
import '../../domain/phone.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/record_card.dart';
import '../../widgets/step_tile.dart';

/// "मिला सामान देखें"
class PublicSearchScreen extends ConsumerStatefulWidget {
  const PublicSearchScreen({super.key});

  @override
  ConsumerState<PublicSearchScreen> createState() => _PublicSearchState();
}

class _PublicSearchState extends ConsumerState<PublicSearchScreen> {
  ItemCat? _cat;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final all = ref.watch(publicFoundProvider);
    final people = all.where((f) => f.isPerson);
    final items =
        all
            .where((f) => !f.isPerson && (_cat == null || f.cat == _cat))
            .toList()
          ..sort((a, b) => b.time.compareTo(a.time));
    return AppPage(
      tab: AppTab.psearch,
      child: Gapped(
        children: [
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              PageTitle(l.psTitle),
              FilledButton.icon(
                icon: const Icon(Icons.note_add_outlined),
                label: Text(l.tabPReport),
                onPressed: () => context.go(AppTab.preport.path),
              ),
            ],
          ),
          Muted(l.psIntro),
          if (people.isNotEmpty)
            ToneBox(
              tone: BoxTone.warn,
              child: Gapped(
                gap: 6,
                children: [
                  for (final p in people) Text(labels.publicPersonLine(p)),
                ],
              ),
            ),
          Labeled(
            label: l.fCat,
            child: CategoryPicker(
              value: _cat,
              includeAll: true,
              onChanged: (c) => setState(() => _cat = c),
            ),
          ),
          if (items.isEmpty) Muted(l.psEmpty),
          AutoGrid(
            children: [
              for (final f in items) KpCard(child: PublicFoundView(f)),
            ],
          ),
        ],
      ),
    );
  }
}

/// "अपनी रिपोर्ट देखें"
class PublicTrackScreen extends ConsumerStatefulWidget {
  const PublicTrackScreen({super.key});

  @override
  ConsumerState<PublicTrackScreen> createState() => _PublicTrackState();
}

class _PublicTrackState extends ConsumerState<PublicTrackScreen> {
  final _query = TextEditingController();

  /// Finds the reports that were asked for; null before the first search.
  bool Function(Rec)? _wanted;
  int _phoneSearchCount = 0;
  bool _revealQuery = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    final q = _query.text.trim().toUpperCase();
    final phone = isValidMobile(q) ? ref.read(repoProvider).phone(q) : null;
    if (phone != null) {
      _query.clear();
      _phoneSearchCount++;
    }
    final matches = phone == null
        ? (Rec r) => r.id == q
        : (Rec r) => r.mobile == phone;
    setState(() => _wanted = (r) => r.kind == RecKind.lost && matches(r));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final wanted = _wanted;
    final reports = wanted == null
        ? const <Rec>[]
        : ref.watch(recsProvider).where(wanted).toList();
    return AppPage(
      tab: AppTab.ptrack,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Gapped(
          children: [
            PageTitle(l.tabPTrack),
            KpCard(
              child: Gapped(
                gap: 10,
                children: [
                  Labeled(
                    label: l.ptField,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _query,
                      builder: (context, input, _) {
                        final looksLikeId =
                            input.text.trim().isEmpty ||
                            RegExp(r'^[a-zA-Z]').hasMatch(input.text.trimLeft());
                        return TextField(
                          // Replace the browser's input and accessibility node
                          // when a mobile search completes, clearing their cached value.
                          key: ValueKey(_phoneSearchCount),
                          controller: _query,
                          obscureText: !looksLikeId && !_revealQuery,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            hintText: l.ptHint,
                            suffixIcon: looksLikeId
                                ? null
                                : IconButton(
                                    tooltip: _revealQuery
                                        ? l.hideNumber
                                        : l.showNumber,
                                    onPressed: () => setState(
                                      () => _revealQuery = !_revealQuery,
                                    ),
                                    icon: Icon(
                                      _revealQuery
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                          ),
                          onSubmitted: (_) => _search(),
                        );
                      },
                    ),
                  ),
                  FilledButton(onPressed: _search, child: Text(l.ptSee)),
                ],
              ),
            ),
            if (wanted != null && reports.isEmpty) Muted(l.ptNone),
            for (final r in reports) _ReportStatus(r),
          ],
        ),
      ),
    );
  }
}

/// Progress of one report. Shows what was lost, never who reported it.
class _ReportStatus extends ConsumerWidget {
  const _ReportStatus(this.report);

  final Rec report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final closed = report.status == RecStatus.closed;
    final best = ref
        .watch(repoProvider)
        .matcher
        .candidatesFor(report, ref.watch(recsProvider))
        .firstOrNull;
    final matched = (best?.score.value ?? 0) >= MatchRules.notifyAt;
    return KpCard(
      child: Gapped(
        gap: 10,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${report.id} · ${ref.watch(labelsProvider).title(report)}',
                style: context.text.titleMedium,
              ),
              StatusPill(report),
            ],
          ),
          StepTile(number: 1, done: true, title: l.ptStep1),
          StepTile(number: 2, done: closed || matched, title: l.ptStep2),
          StepTile(number: 3, done: closed, title: l.ptStep3),
          if (!closed && matched)
            ToneBox(tone: BoxTone.ok, child: Text(l.ptHasMatch)),
        ],
      ),
    );
  }
}
