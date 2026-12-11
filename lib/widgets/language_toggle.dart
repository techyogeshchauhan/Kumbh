import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/session.dart';

/// Switches to the other language, whose own name is on the button.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.color, this.compact = false});

  /// Text and border colour; the theme's when null.
  final Color? color;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = ref.watch(sessionProvider.select((s) => s.language)).other;
    final ink = color;
    return OutlinedButton.icon(
      style: ink == null && !compact
          ? null
          : OutlinedButton.styleFrom(
              foregroundColor: ink,
              side: ink == null
                  ? null
                  : BorderSide(color: ink.withValues(alpha: .6), width: 1.5),
              minimumSize: compact ? const Size(0, 36) : null,
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
            ),
      onPressed: () => ref.read(sessionProvider.notifier).setLanguage(other),
      icon: Icon(Icons.translate, size: compact ? 16 : null),
      label: Text(other.strings.languageName),
    );
  }
}
