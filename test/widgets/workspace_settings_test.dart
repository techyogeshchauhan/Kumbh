import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/app/providers.dart';
import 'package:khoya_paya/app/session.dart';
import 'package:khoya_paya/app/tabs.dart';
import 'package:khoya_paya/app/theme.dart';
import 'package:khoya_paya/l10n/gen/app_l10n.dart';
import 'package:khoya_paya/widgets/app_page.dart';

import '../helpers.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<ProviderContainer> pumpHost(
    WidgetTester tester, {
    required Size size,
    Role role = Role.staff,
    String kendraId = 'KP-1',
    Language language = Language.en,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size * 3.0;
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
    });

    final repo = await openTestRepo();
    await repo.setLanguage(language);
    await repo.db.putSetting('role', role.name);
    await repo.db.putSetting('kendra', kendraId);
    addTearDown(repo.db.close);

    final session = Session(
      role: role,
      kendraId: kendraId,
      language: language,
      started: true,
    );

    final container = ProviderContainer(
      overrides: [
        repoProvider.overrideWithValue(repo),
        initialSessionProvider.overrideWithValue(session),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _SettingsTestApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'Samsung phone light mode: Settings dialog fits without scrolling, shows Role and Centre dropdowns without duplicate labels',
    (tester) async {
      await pumpHost(tester, size: const Size(360, 800));

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Role'), findsOneWidget);
      expect(find.text('Centre'), findsOneWidget);
      expect(find.textContaining('Your centre'), findsNothing);
      expect(find.textContaining('Your Centre'), findsNothing);

      expect(find.byType(DropdownButtonFormField<Role>), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);

      final scrollable = tester.widget<Scrollable>(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(Scrollable),
        ),
      );
      final scrollState = tester.state<ScrollableState>(
        find.byWidget(scrollable),
      );
      expect(scrollState.position.maxScrollExtent, 0.0);
    },
  );

  testWidgets(
    'Selecting role or centre keeps dialog open; Save applies changes',
    (tester) async {
      final container = await pumpHost(
        tester,
        size: const Size(360, 800),
        kendraId: 'KP-1',
      );

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      // Open Centre dropdown and pick KP-2.
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Haridwar Junction (KP-2)').last);
      await tester.pumpAndSettle();

      // Dialog stays open after selecting centre; session hasn't updated yet.
      expect(find.byType(Dialog), findsOneWidget);
      expect(container.read(sessionProvider).kendraId, 'KP-1');
      expect(find.text('Har Ki Pauri (KP-1)'), findsOneWidget);

      // Switch Role to Pilgrim -> dialog stays open, Centre hides.
      await tester.tap(find.byType(DropdownButtonFormField<Role>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilgrim').last);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(container.read(sessionProvider).role, Role.staff);

      // Switch back to Centre staff -> KP-2 selection is preserved.
      await tester.tap(find.byType(DropdownButtonFormField<Role>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Centre staff').last);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Haridwar Junction (KP-2)'), findsOneWidget);

      // Tap Save -> dialog closes and changes take effect.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(container.read(sessionProvider).kendraId, 'KP-2');
      expect(find.text('Haridwar Junction (KP-2)'), findsOneWidget);
    },
  );

  testWidgets(
    'Cancel, Close, and Android back discard pending changes',
    (tester) async {
      final container = await pumpHost(
        tester,
        size: const Size(360, 800),
        kendraId: 'KP-1',
      );

      // Change centre then tap Cancel.
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Haridwar Junction (KP-2)').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(container.read(sessionProvider).kendraId, 'KP-1');

      // Change role then tap header close button (X).
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<Role>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilgrim').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(container.read(sessionProvider).role, Role.staff);

      // Change role then press Android Back (Navigator pop).
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<Role>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilgrim').last);
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(container.read(sessionProvider).role, Role.staff);
    },
  );

  testWidgets(
    'Dark mode & Hindi language render cleanly and switch role on Save',
    (tester) async {
      final container = await pumpHost(
        tester,
        size: const Size(360, 800),
        language: Language.hi,
        brightness: Brightness.dark,
      );

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.text('सेटिंग्स'), findsOneWidget);
      expect(find.text('भूमिका'), findsOneWidget);
      expect(find.text('केंद्र'), findsOneWidget);
      expect(find.text('आपका केंद्र'), findsNothing);
      expect(find.text('रद्द करें'), findsOneWidget);
      expect(find.text('सहेजें'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<Role>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('यात्री').last);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);

      await tester.tap(find.text('सहेजें'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(container.read(sessionProvider).role, Role.public);
      expect(find.text('यात्री'), findsOneWidget);
    },
  );

  testWidgets(
    'Accessible and consistent on tablet viewport',
    (tester) async {
      await pumpHost(tester, size: const Size(800, 1000));
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final dialogBox = tester.getSize(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(ConstrainedBox),
        ).first,
      );
      expect(dialogBox.width, lessThanOrEqualTo(400));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Accessible and consistent on desktop viewport',
    (tester) async {
      await pumpHost(tester, size: const Size(1280, 800));
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final dialogBox = tester.getSize(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(ConstrainedBox),
        ).first,
      );
      expect(dialogBox.width, lessThanOrEqualTo(400));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    },
  );
}

class _SettingsTestApp extends ConsumerWidget {
  const _SettingsTestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final role = session.role ?? Role.staff;
    return MaterialApp(
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: session.language.locale,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      home: AppPage(
        tab: AppTab.home(role),
        child: const SizedBox(height: 100),
      ),
    );
  }
}
