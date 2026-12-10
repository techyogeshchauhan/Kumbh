import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Ganga at dusk: sandstone surfaces, river-blue ink and lamp-lit accents.
@immutable
class KpColors extends ThemeExtension<KpColors> {
  const KpColors({
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.saffron,
    required this.saffronInk,
    required this.header,
    required this.ganga,
    required this.red,
    required this.ok,
    required this.soft,
    required this.onAction,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color mute;
  final Color line;
  final Color saffron;

  /// Darker saffron for text and icons on [soft].
  final Color saffronInk;
  final Color header;

  /// Ganga blue: primary actions.
  final Color ganga;

  /// Vermilion: urgent states only.
  final Color red;
  final Color ok;
  final Color soft;
  final Color onAction;

  static const markBg = Color(0xFFFFE08A);
  static const markInk = Color(0xFF22190F);

  static const light = KpColors(
    bg: Color(0xFFF5F2E9),
    card: Color(0xFFFFFDF7),
    ink: Color(0xFF153540),
    mute: Color(0xFF52646A),
    line: Color(0xFFD5D4C8),
    saffron: Color(0xFFB95314),
    saffronInk: Color(0xFF91420F),
    header: Color(0xFF092E3B),
    ganga: Color(0xFF075865),
    red: Color(0xFFAA2935),
    ok: Color(0xFF1E684F),
    soft: Color(0xFFFBEACD),
    onAction: Color(0xFFFFFFFF),
  );

  static const dark = KpColors(
    bg: Color(0xFF0B2028),
    card: Color(0xFF122D36),
    ink: Color(0xFFF8F3E5),
    mute: Color(0xFFB1C6C8),
    line: Color(0xFF37515A),
    saffron: Color(0xFFFFAD65),
    saffronInk: Color(0xFFFFC588),
    header: Color(0xFF061D29),
    ganga: Color(0xFF86D7D5),
    red: Color(0xFFFF9B9B),
    ok: Color(0xFF85DAB2),
    soft: Color(0xFF3C3128),
    onAction: Color(0xFF10272D),
  );

  @override
  KpColors copyWith() => this;

  @override
  KpColors lerp(KpColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension KpTheme on BuildContext {
  KpColors get kp => Theme.of(this).extension<KpColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? KpColors.dark : KpColors.light;

  TextStyle head(double size, [FontWeight w = FontWeight.w700]) =>
      GoogleFonts.baloo2(
        fontSize: size,
        fontWeight: w,
        height: 1.25,
        color: c.ink,
      );
  TextStyle body(double size, [FontWeight w = FontWeight.w400]) =>
      GoogleFonts.hind(
        fontSize: size,
        fontWeight: w,
        height: 1.38,
        color: c.ink,
      );

  final text = TextTheme(
    displaySmall: head(34),
    headlineMedium: head(28),
    headlineSmall: head(25),
    titleLarge: head(20),
    titleMedium: body(17, FontWeight.w600),
    titleSmall: body(15, FontWeight.w600),
    bodyLarge: body(17),
    bodyMedium: body(16),
    bodySmall: body(14.5).copyWith(color: c.mute),
    labelLarge: body(16, FontWeight.w600),
    labelMedium: body(14, FontWeight.w600),
    labelSmall: body(13, FontWeight.w600),
  );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );
  const buttonSize = Size(64, 48);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 8);

  OutlineInputBorder border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.ganga,
      onPrimary: c.onAction,
      secondary: c.saffron,
      onSecondary: c.onAction,
      error: c.red,
      onError: c.onAction,
      surface: c.card,
      onSurface: c.ink,
      onSurfaceVariant: c.mute,
      outline: c.line,
      outlineVariant: c.line,
      surfaceContainerHighest: c.soft,
      surfaceTint: Colors.transparent,
    ),
    scaffoldBackgroundColor: c.bg,
    textTheme: text,
    extensions: [c],
    dividerColor: c.line,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: text.labelLarge,
        foregroundColor: c.ganga,
        side: BorderSide(color: c.ganga, width: 1.5),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.bg,
      isDense: true,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      hintStyle: text.bodyMedium!.copyWith(color: c.mute),
      enabledBorder: border(Color.lerp(c.line, c.mute, .52)!),
      border: border(c.line),
      focusedBorder: border(c.ganga, 2.5),
      errorBorder: border(c.red),
      focusedErrorBorder: border(c.red, 2.5),
      errorStyle: text.labelSmall!.copyWith(color: c.red),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: text.titleSmall!.copyWith(color: c.bg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      showDragHandle: true,
    ),
  );
}
