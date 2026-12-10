import 'dart:ui';

import '../l10n/gen/app_l10n.dart';

enum Language {
  hi,
  en;

  Locale get locale => Locale(name);

  AppL10n get strings => lookupAppL10n(locale);

  Language get other => this == hi ? en : hi;
}
