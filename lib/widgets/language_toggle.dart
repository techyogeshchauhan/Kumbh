import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/session.dart';

/// Switches to the other language, whose own name is on the button.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key, this.color});

  /// Text and border colour; the theme's when null.
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = ref.watch(sessionProvider.select((s) => s.language)).other;
    final ink = color;
    return OutlinedButton.icon(
      style: ink == null
          ? null
          : OutlinedButton.styleFrom(
              foregroundColor: ink,
              side: BorderSide(color: ink.withValues(alpha: .6), width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
      onPressed: () => ref.read(sessionProvider.notifier).setLanguage(other),
      icon: const Icon(Icons.translate),
      label: Text(other.strings.languageName),
    );
  }
}
