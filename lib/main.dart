import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/language.dart';
import 'app/providers.dart';
import 'app/session.dart';
import 'data/db.dart';
import 'data/photo_store.dart';
import 'data/repository.dart';
import 'domain/kendras.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts ship inside the app: the mela network cannot be relied on.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Baloo2', 'Hind']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/google_fonts/OFL-$font.txt'));
    }
  });

  for (final language in Language.values) {
    await initializeDateFormatting(language.name);
  }
  final config = AppConfig.fromJson(
    jsonDecode(await rootBundle.loadString('assets/config/app_config.json'))
        as Map<String, dynamic>,
  );
  final repo = KendraRepository(
    db: AppDb(),
    photos: await openPhotoStore(),
    config: config,
    requireStaffIdentity: !const bool.fromEnvironment('KUMBH_DEMO_ROLE_SWITCH'),
  );
  await repo.init();
  final session = await Session.load(repo);

  runApp(
    ProviderScope(
      overrides: [
        repoProvider.overrideWithValue(repo),
        initialSessionProvider.overrideWithValue(session),
      ],
      child: const KhoyaPayaApp(),
    ),
  );
}
