import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/labels.dart';
import '../../app/providers.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/app_page.dart';
import '../../widgets/common.dart';
import '../../widgets/open_qr.dart';
import '../../widgets/record_card.dart';

enum StatusFilter {
  open({RecStatus.open, RecStatus.stored}),
  done({RecStatus.closed, RecStatus.returned}),
  thana({RecStatus.thana});

  const StatusFilter(this.statuses);

  final Set<RecStatus> statuses;
}

/// Newest first, keeping only what passes every filter that is set.
List<Rec> filterRegister(
  List<Rec> recs,
  Labels labels, {
  RecKind? kind,
  StatusFilter? status,
  String? kendra,
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  bool matchesText(Rec r) => [
    r.id,
    r.name,
    r.desc,
    r.pname ?? '',
    r.clothes ?? '',
    labels.title(r),
  ].join(' ').toLowerCase().contains(q);
  return [
    for (final r in recs)
      if ((kind == null || r.kind == kind) &&
          (status == null || status.statuses.contains(r.status)) &&
          (kendra == null || r.kendra == kendra) &&
          (q.isEmpty || matchesText(r)))
        r,
  ]..sort((a, b) => b.time.compareTo(a.time));
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const _page = 50;

  RecKind? _kind;
  StatusFilter? _status;
  String? _kendra;
  String _query = '';
  int _shown = _page;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final config = ref.watch(configProvider);
    final labels = ref.watch(labelsProvider);
    final rows = filterRegister(
      ref.watch(recsProvider),
      labels,
      kind: _kind,
      status: _status,
      kendra: _kendra,
      query: _query,
    );
    return AppPage(
      tab: AppTab.recs,
      child: Gapped(
        children: [
          PageTitle(
            l.recsTitle,
            intro: l.recsIntro(config.unclaimedAfter.inDays),
          ),
          KpCard(
            child: Gapped(
              children: [
                AutoGrid(
                  minWidth: 150,
                  gap: 12,
                  children: [
                    Labeled(
                      label: l.rKind,
                      child: KpDropdown<RecKind?>(
                        value: _kind,
                        items: [
                          (null, l.rAll),
                          (RecKind.found, l.rKindFound),
                          (RecKind.lost, l.rKindLost),
                        ],
                        onChanged: (v) => setState(() => _kind = v),
                      ),
                    ),
                    Labeled(
                      label: l.rStatus,
                      child: KpDropdown<StatusFilter?>(
                        value: _status,
                        items: [
                          (null, l.rAll),
                          (StatusFilter.open, l.rStatusOpen),
                          (StatusFilter.done, l.rStatusDone),
                          (StatusFilter.thana, l.rStatusThana),
                        ],
                        onChanged: (v) => setState(() => _status = v),
                      ),
                    ),
                    Labeled(
                      label: l.rKendra,
                      child: KpDropdown<String?>(
                        value: _kendra,
                        items: [
                          (null, l.rAll),
                          for (final k in ref.watch(kendrasProvider).all)
                            (k.id, labels.kendraName(k)),
                          (webKendra, l.rOnline),
                        ],
                        onChanged: (v) => setState(() => _kendra = v),
                      ),
                    ),
                    Labeled(
                      label: l.rSearch,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: l.rSearchHint,
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                  ],
                ),
                if (rows.isEmpty) Muted(l.rEmpty),
                Column(children: [for (final r in rows.take(_shown)) _Row(r)]),
                if (rows.length > _shown)
                  OutlinedButton(
                    onPressed: () => setState(() => _shown += _page),
                    child: Text(l.rMore),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of the register. Tapping it opens the record.
class _Row extends ConsumerWidget {
  const _Row(this.rec);

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final r = rec;

    final id = Gapped(
      gap: 0,
      children: [
        Text(r.id, style: context.text.titleSmall),
        Muted(r.isFound ? l.rKindFound : l.rKindLost),
      ],
    );
    final what = Gapped(
      gap: 0,
      children: [
        Text(labels.title(r), style: context.text.titleSmall),
        Text(r.desc),
        if (r.hand != null)
          Muted(l.rHanded(labels.receiver(r.hand!), labels.time(r.hand!.at))),
      ],
    );
    final where = Gapped(
      gap: 0,
      children: [
        Text(labels.kendra(r.kendra), style: context.text.bodySmall),
        Muted(labels.time(r.time)),
      ],
    );
    final state = Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [StatusPill(r), ThanaButton(r)],
    );

    return InkWell(
      onTap: () => context.push(recordPath(r.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.kp.line)),
        ),
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth > 700
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    SizedBox(width: 110, child: id),
                    Expanded(flex: 4, child: what),
                    Expanded(flex: 3, child: where),
                    Expanded(flex: 3, child: state),
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  child: Gapped(
                    gap: 6,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Expanded(child: id),
                          Flexible(child: state),
                        ],
                      ),
                      what,
                      where,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// "थाने भेजें" for items nobody claimed in time; nothing otherwise.
class ThanaButton extends ConsumerWidget {
  const ThanaButton(this.rec, {super.key});

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoProvider);
    if (!repo.canSendToThana(rec)) return const SizedBox.shrink();
    final l = context.l;
    return OutlinedButton(
      onPressed: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(l.thanaConfirm(rec.id)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.thanaSend),
              ),
            ],
          ),
        );
        if (ok != true) return;
        await repo.sendToThana(rec.id);
        if (context.mounted) toast(context, l.thanaToast(rec.id));
      },
      child: Text(l.thanaSend),
    );
  }
}
