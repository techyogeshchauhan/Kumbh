import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import '../domain/redact.dart';
import '../l10n/gen/app_l10n.dart';

extension L10nContext on BuildContext {
  AppL10n get l => AppL10n.of(this);
}

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(milliseconds: 2600),
      ),
    );
}

class KpCard extends StatelessWidget {
  const KpCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.kp.card,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.kp.line),
      borderRadius: BorderRadius.circular(12),
    ),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      width: double.infinity,
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  );
}

/// Left-aligned column whose children are [gap] apart.
class Gapped extends StatelessWidget {
  const Gapped({super.key, required this.children, this.gap = 10});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: gap,
    children: children,
  );
}

/// As many equal columns of at least [minWidth] as fit, like the prototype's
/// `repeat(auto-fit, minmax(minWidth, 1fr))`.
class AutoGrid extends StatelessWidget {
  const AutoGrid({
    super.key,
    required this.children,
    this.minWidth = 300,
    this.gap = 10,
  });

  final List<Widget> children;
  final double minWidth;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final fit = ((box.maxWidth + gap) / (minWidth + gap)).floor();
      final columns = max(1, min(fit, children.length));
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          // Rounded down so that the last column never wraps.
          for (final c in children)
            SizedBox(width: width.floorToDouble(), child: c),
        ],
      );
    },
  );
}

enum BoxTone { soft, ok, warn }

/// Tinted message box: note, success or warning.
class ToneBox extends StatelessWidget {
  const ToneBox({super.key, required this.child, this.tone = BoxTone.soft});

  final Widget child;
  final BoxTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.kp;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: switch (tone) {
          BoxTone.soft => c.soft,
          BoxTone.ok => c.ok.withValues(alpha: .13),
          BoxTone.warn => c.red.withValues(alpha: .12),
        },
      ),
      child: DefaultTextStyle.merge(
        style: tone == BoxTone.warn
            ? TextStyle(color: c.red, fontWeight: FontWeight.w500)
            : null,
        child: child,
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.intro});

  final String title;
  final String? intro;

  @override
  Widget build(BuildContext context) => Gapped(
    gap: 4,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: context.text.headlineSmall),
      ),
      if (intro != null)
        Text(
          intro!,
          style: context.text.bodyMedium!.copyWith(color: context.kp.mute),
        ),
    ],
  );
}

/// Small grey text.
class Muted extends StatelessWidget {
  const Muted(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.text.bodySmall);
}

/// Saffron button for the one main action of a form.
class SaffronButton extends StatelessWidget {
  const SaffronButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(backgroundColor: context.kp.saffron),
    onPressed: onPressed,
    child: Text(label),
  );
}

class RedButton extends StatelessWidget {
  const RedButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      foregroundColor: context.kp.red,
      side: BorderSide(color: context.kp.red, width: 1.5),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

/// Round chip that can be selected, with an optional line icon.
class KpChip extends StatelessWidget {
  const KpChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kp;
    final fill = c.ganga;
    final ink = selected ? c.onAction : c.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? fill : c.bg,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? fill : c.line, width: 1.5),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (icon != null) Icon(icon, size: 21, color: ink),
                  Flexible(
                    child: Text(
                      label,
                      style: context.text.bodyMedium!.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Number in a coloured pill.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '$count',
      style: context.text.labelSmall!.copyWith(color: Colors.white),
    ),
  );
}

/// A form control with its label above it.
class Labeled extends StatelessWidget {
  const Labeled({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Gapped(
    gap: 3,
    children: [
      Text(label, style: context.text.labelMedium),
      child,
    ],
  );
}

class KpDropdown<T> extends StatelessWidget {
  const KpDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.kp;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<T>(
      // The field keeps its own state, so a value set from outside needs a new
      // field.
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      menuMaxHeight: 320,
      borderRadius: BorderRadius.circular(12),
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.mute),
      style: context.text.bodyMedium,
      dropdownColor: isDark ? Color.lerp(c.card, Colors.white, .08)! : c.card,
      items: [
        for (final (v, text) in items)
          DropdownMenuItem(
            value: v,
            child: Text(text, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => onChanged(v as T),
    );
  }
}

/// Accepts digits only. Devanagari digits from a Hindi keyboard become ASCII.
class DigitsFormatter extends TextInputFormatter {
  const DigitsFormatter(this.maxLength);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = asciiDigits(newValue.text).replaceAll(RegExp(r'\D'), '');
    if (text.length > maxLength) text = text.substring(0, maxLength);
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
