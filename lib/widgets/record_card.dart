import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../app/theme.dart';
import '../domain/matching.dart';
import '../domain/models.dart';
import '../domain/public_view.dart';
import 'common.dart';

IconData categoryIcon(ItemCat? cat) => switch (cat) {
  ItemCat.bag => Icons.luggage_outlined,
  ItemCat.purse => Icons.wallet_outlined,
  ItemCat.mobile => Icons.smartphone_outlined,
  ItemCat.docs => Icons.description_outlined,
  ItemCat.jewel => Icons.diamond_outlined,
  ItemCat.keys => Icons.key_outlined,
  ItemCat.clothes => Icons.checkroom_outlined,
  ItemCat.other || null => Icons.inventory_2_outlined,
};

/// A single selector on phones, directly visible category chips on wider forms.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.includeAll = false,
  });
  final ItemCat? value;
  final ValueChanged<ItemCat?> onChanged;
  final bool includeAll;

  @override
  Widget build(BuildContext context) {
    final items = <(ItemCat?, String)>[
      if (includeAll) (null, context.l.psAll),
      for (final cat in ItemCat.values) (cat, context.l.catName(cat.name)),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 600 ||
            MediaQuery.textScalerOf(context).scale(16) > 20) {
          return KpDropdown<ItemCat?>(
            value: value,
            items: items,
            onChanged: onChanged,
          );
        }
        return Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (cat, label) in items)
              KpChip(
                label: label,
                selected: value == cat,
                icon: cat == null ? null : categoryIcon(cat),
                onTap: () => onChanged(cat),
              ),
          ],
        );
      },
    );
  }
}

const personIcon = Icons.person_outline;

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.color, this.fill});

  final String text;
  final Color color;
  final Color? fill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: fill ?? color.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(text, style: context.text.labelSmall!.copyWith(color: color)),
  );
}

class StatusPill extends ConsumerWidget {
  const StatusPill(this.rec, {super.key});

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kp;
    final (color, fill) = switch (rec.status) {
      RecStatus.open => (c.ganga, null),
      RecStatus.closed || RecStatus.returned => (c.ok, null),
      RecStatus.thana => (c.mute, c.line),
      RecStatus.stored => rec.isPerson ? (c.red, null) : (c.saffronInk, c.soft),
    };
    return Pill(
      ref.watch(labelsProvider).status(rec),
      color: color,
      fill: fill,
    );
  }
}

/// Photo of the record, or a line icon for its category. Tap to enlarge.
class _Thumb extends ConsumerWidget {
  const _Thumb({required this.photoPath, required this.icon});

  final String? photoPath;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kp;
    final path = photoPath;
    final image = path == null
        ? null
        : ref.watch(repoProvider).photos.image(path);
    final fallback = Icon(icon, color: c.saffronInk, size: 28);
    return Material(
      color: c.soft,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: image == null
            ? null
            : () => showDialog<void>(
                context: context,
                builder: (dialogContext) => Dialog(
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: Image(
                          image: image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Padding(
                            padding: EdgeInsets.all(32),
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: IconButton.filledTonal(
                          tooltip: dialogContext.l.close,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        child: SizedBox.square(
          dimension: 48,
          child: image == null
              ? fallback
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.thumb,
    required this.title,
    required this.lines,
    required this.meta,
    this.pill,
  });

  final Widget thumb;
  final String title;
  final Widget? pill;
  final List<String> lines;
  final List<String> meta;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      thumb,
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: context.text.titleMedium),
                ?pill,
              ],
            ),
            for (final t in lines)
              if (t.isNotEmpty) Text(t),
            for (final t in meta) Muted(t),
          ],
        ),
      ),
    ],
  );
}

/// A register entry as staff see it. Never put this on a public screen: use
/// [PublicFoundView] there.
class RecordView extends ConsumerWidget {
  const RecordView(this.rec, {super.key});

  final Rec rec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final r = rec;
    final clothes = r.clothes ?? '';
    final pname = r.pname ?? '';
    final place = labels.kendra(r.place);
    final time = labels.time(r.time);
    return _Layout(
      thumb: _Thumb(
        photoPath: r.photoPath,
        icon: r.isPerson ? personIcon : categoryIcon(r.cat),
      ),
      title: labels.title(r),
      pill: StatusPill(r),
      lines: [
        if (pname.isNotEmpty) l.recName(pname),
        if (clothes.isNotEmpty) l.recClothes(clothes),
        r.desc,
      ],
      meta: [
        r.isFound ? l.recFoundAt(place, time) : l.recLastSeen(place, time),
        [
          r.id,
          if (r.isFound) ...[
            l.recKendra(labels.kendra(r.kendra)),
            if (r.rack != null) l.recRack(labels.rack(r.rack!)),
            if (r.name.isNotEmpty) l.recDepositedBy(r.name),
          ] else ...[
            l.recRegisteredAt(labels.kendra(r.kendra)),
            l.recReportBy(r.name, r.mobile?.masked ?? ''),
          ],
        ].join(' · '),
      ],
    );
  }
}

/// A stored item as pilgrims see it.
class PublicFoundView extends ConsumerWidget {
  const PublicFoundView(this.found, {super.key});

  final PublicFound found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final f = found;
    final clothes = f.clothes ?? '';
    return _Layout(
      thumb: _Thumb(
        photoPath: f.photoPath,
        icon: f.isPerson ? personIcon : categoryIcon(f.cat),
      ),
      title: labels.publicTitle(f),
      pill: f.isPerson
          ? Pill(l.statusStoredPerson, color: context.kp.red)
          : Pill(
              l.statusStoredItem,
              color: context.kp.saffronInk,
              fill: context.kp.soft,
            ),
      lines: [if (clothes.isNotEmpty) l.recClothes(clothes), f.desc],
      meta: [
        l.recFoundAt(labels.kendra(f.place), labels.time(f.time)),
        '${f.id} · ${l.recKendra(labels.kendra(f.kendra))}',
      ],
    );
  }
}

/// Match score as a bar with the reasons, and an action next to it.
class ScoreBar extends ConsumerWidget {
  const ScoreBar(this.score, {super.key, this.action});

  final MatchScore score;
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kp;
    final reasons = ref.watch(labelsProvider).reasons(score);
    return Gapped(
      gap: 8,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: score.value / 100,
            minHeight: 8,
            color: c.ganga,
            backgroundColor: c.line,
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.l.scoreLine(score.value, reasons),
              style: context.text.bodySmall!.copyWith(color: c.ink),
            ),
            ?action,
          ],
        ),
      ],
    );
  }
}
