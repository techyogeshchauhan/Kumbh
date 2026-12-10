import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/language.dart';
import '../../app/session.dart';
import '../../app/theme.dart';
import '../../widgets/brand_logo.dart';

const _cream = Color(0xFFFFE7B5);

/// First screen of every start: the ghat at dusk and a choice of language.
/// Nothing here depends on the current language, so anyone can read it.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final night = KpColors.dark.header;
    final hi = Language.hi.strings;
    final en = Language.en.strings;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: night,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _Ghat(fadeTo: night),
            SafeArea(
              // Scrolls only when large text or a short screen needs it.
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 430),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: night.withValues(alpha: .94),
                      border: Border.all(color: _cream.withValues(alpha: .35)),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BrandLogo(size: 60),
                        const SizedBox(height: 8),
                        Text(
                          en.appTitle,
                          textAlign: TextAlign.center,
                          style: context.text.displaySmall!.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        for (final l in [hi, en])
                          Text(
                            l.appSubtitle,
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium!.copyWith(
                              color: _cream,
                            ),
                          ),
                        const Divider(height: 24, color: Color(0x556D9298)),
                        Text(
                          '${hi.chooseLanguage}\n${en.chooseLanguage}',
                          textAlign: TextAlign.center,
                          style: context.text.titleMedium!.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: const Row(
                            spacing: 12,
                            children: [
                              Expanded(child: _LanguageButton(Language.hi)),
                              Expanded(child: _LanguageButton(Language.en)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The painting behind the text, fading into the night above and below.
class _Ghat extends StatelessWidget {
  const _Ghat({required this.fadeTo});

  final Color fadeTo;

  @override
  Widget build(BuildContext context) => Align(
    alignment: const Alignment(0, .35),
    child: FractionallySizedBox(
      heightFactor: 1,
      widthFactor: 1,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              fadeTo,
              fadeTo.withValues(alpha: 0),
              fadeTo.withValues(alpha: 0),
              fadeTo,
            ],
            stops: const [0, .3, .68, 1],
          ),
        ),
        child: Image.asset(
          'assets/brand/haridwar_dusk.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(.94, 0),
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

class _LanguageButton extends ConsumerWidget {
  const _LanguageButton(this.language);

  final Language language;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: _cream,
      foregroundColor: KpColors.markInk,
      minimumSize: const Size.fromHeight(48),
      textStyle: context.text.headlineSmall,
    ),
    onPressed: () => ref.read(sessionProvider.notifier).setLanguage(language),
    child: Text(language.strings.languageName),
  );
}
