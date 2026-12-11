import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/app/app.dart';
import 'package:khoya_paya/app/providers.dart';
import 'package:khoya_paya/app/tabs.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/features/dashboard/dashboard_screen.dart';
import 'package:khoya_paya/features/verify/verify_controller.dart';
import 'package:khoya_paya/widgets/common.dart';
import 'package:khoya_paya/widgets/rec_form.dart';

import '../helpers.dart';

void main() {
  late KendraRepository repo;
  late FakePhotoStore photos;
  final now = DateTime(2027, 3, 6, 12);

  setUp(() async {
    photos = FakePhotoStore();
    repo = await openTestRepo(photos: photos, now: () => now);
  });

  tearDown(() => repo.db.close());

  test(
    'B-6: restarting VerifyController for the same pair allocates a new session id and resets checklist',
    () {
      final container = ProviderContainer(
        overrides: [repoProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(verifyProvider.notifier);
      ctrl.start('KP2-L-0001', 'KP1-F-0001');
      final first = container.read(verifyProvider)!;
      expect(first.id, 1);

      ctrl.update((v) => v.copyWith(otpInput: '1234', secretOk: true));
      expect(container.read(verifyProvider)!.checklist.otpInput, '1234');

      // Restarting the same (lostId, foundId) pair must yield a fresh session id
      // and clean checklist so VerifyScreen's ValueKey resets text controllers.
      ctrl.start('KP2-L-0001', 'KP1-F-0001');
      final second = container.read(verifyProvider)!;
      expect(second.id, greaterThan(first.id));
      expect(second.checklist.otpInput, isEmpty);
      expect(second.checklist.secretOk, isNull);
    },
  );

  testWidgets(
    'B-9, B-7, B-12: dashboard renders with Material ancestors, RecForm syncs place on kendra change, and mobile toggles work',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [repoProvider.overrideWithValue(repo)],
          child: const KhoyaPayaApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Advance past splash if there is a start button, then pick Staff role.
      for (var i = 0; i < 4; i++) {
        if (find.byType(DashboardScreen).evaluate().isNotEmpty) break;
        final staffText = find.textContaining('कर्मचारी');
        if (staffText.evaluate().isNotEmpty) {
          await tester.ensureVisible(staffText.first);
          await tester.tap(staffText.first);
          await tester.pumpAndSettle();
          continue;
        }
        final primaryBtn = find.byType(FilledButton);
        if (primaryBtn.evaluate().isNotEmpty) {
          await tester.ensureVisible(primaryBtn.first);
          await tester.tap(primaryBtn.first);
          await tester.pumpAndSettle();
          continue;
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      }
      expect(find.byType(DashboardScreen), findsOneWidget);

      // B-9: Dashboard mounts inside Material ancestors with KpCard backed by Material.
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(KpCard),
          matching: find.byType(Material),
        ),
        findsWidgets,
      );

      // Navigate to Found tab to inspect RecForm.
      await tester.tap(find.textContaining('मिला:').first);
      await tester.pumpAndSettle();
      expect(find.byType(RecForm), findsOneWidget);

      // B-7: Switching selected kendra in header dropdown updates RecForm place.
      final kendraDrop = find.byType(DropdownButton<String>).first;
      await tester.tap(kendraDrop);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('हरिद्वार जंक्शन').last);
      await tester.pumpAndSettle();
      // Place dropdown inside RecForm should now include 'हरिद्वार जंक्शन'.
      expect(
        find.descendant(
          of: find.byType(RecForm),
          matching: find.textContaining('हरिद्वार जंक्शन'),
        ),
        findsOneWidget,
      );

      // B-12: Typing digits into finder mobile reveals show/hide toggle.
      final phoneFields = find.byWidgetPredicate(
        (w) => w is TextField && w.obscureText,
      );
      expect(phoneFields, findsOneWidget);
      await tester.enterText(phoneFields.first, '9876543210');
      await tester.pump();

      final showTip = find.byTooltip('नंबर दिखाएँ');
      expect(showTip, findsOneWidget);
      await tester.tap(showTip);
      await tester.pump();
      expect(find.byTooltip('नंबर छिपाएँ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Navigate to Bands tab and verify Band mobile toggle works too.
      await tester.tap(find.textContaining('QR बैंड').first);
      await tester.pumpAndSettle();
      final bandPhoneFields = find.byWidgetPredicate(
        (w) => w is TextField && w.obscureText,
      );
      expect(bandPhoneFields, findsOneWidget);
      await tester.enterText(bandPhoneFields.first, '9876543210');
      await tester.pump();
      final bandShowTip = find.byTooltip('नंबर दिखाएँ');
      expect(bandShowTip, findsOneWidget);
      await tester.tap(bandShowTip);
      await tester.pump();
      expect(find.byTooltip('नंबर छिपाएँ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'B-12: Yatri track report screen supports mobile visibility toggle and keeps focus on ID search',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [repoProvider.overrideWithValue(repo)],
          child: const KhoyaPayaApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Advance past splash to Role screen, then select Public / Yatri.
      for (var i = 0; i < 3; i++) {
        final primaryBtn = find.byType(FilledButton);
        if (find.textContaining('यात्री').evaluate().isNotEmpty) break;
        if (primaryBtn.evaluate().isNotEmpty) {
          await tester.tap(primaryBtn.first);
          await tester.pumpAndSettle();
          continue;
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      }

      final roleCtx = tester.element(find.byType(Scaffold).first);
      final l = roleCtx.l;
      final roleTile = find.text(l.rolePublic);
      if (roleTile.evaluate().isNotEmpty) {
        await tester.tap(roleTile.first);
      } else {
        await tester.tap(find.textContaining('यात्री').first);
      }
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppTab.ptrack.label(l)).first);
      await tester.pumpAndSettle();

      final trackField = find.byType(TextField).first;
      await tester.tap(trackField);
      await tester.enterText(trackField, '9876543210');
      await tester.pump();
      final editableFinder = find.descendant(
        of: trackField,
        matching: find.byType(EditableText),
      );
      final editableBefore = tester.state<EditableTextState>(editableFinder);
      expect(editableBefore.widget.focusNode.hasFocus, isTrue);

      final trackShowTip = find.byTooltip('नंबर दिखाएँ');
      expect(trackShowTip, findsOneWidget);
      await tester.tap(trackShowTip);
      await tester.pump();
      expect(find.byTooltip('नंबर छिपाएँ'), findsOneWidget);

      // Switching between digits and a report-ID prefix must keep the same
      // EditableText instance and focus instead of rebuilding via ValueKey(looksLikeId).
      await tester.enterText(trackField, 'KP2-L-0001');
      await tester.pump();
      final editableAfter = tester.state<EditableTextState>(editableFinder);
      expect(identical(editableAfter, editableBefore), isTrue);
      expect(editableAfter.widget.focusNode.hasFocus, isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.textContaining('KP2-L-0001'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Round-2 #1,#2,#5,#6,#8: 360dp phone layout, light status bar overlay, band lookup prefill, and thana confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [repoProvider.overrideWithValue(repo)],
          child: const KhoyaPayaApp(),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 4; i++) {
        if (find.byType(DashboardScreen).evaluate().isNotEmpty) break;
        final staffText = find.textContaining('कर्मचारी');
        if (staffText.evaluate().isNotEmpty) {
          await tester.ensureVisible(staffText.first);
          await tester.tap(staffText.first);
          await tester.pumpAndSettle();
          continue;
        }
        final primaryBtn = find.byType(FilledButton);
        if (primaryBtn.evaluate().isNotEmpty) {
          await tester.ensureVisible(primaryBtn.first);
          await tester.tap(primaryBtn.first);
          await tester.pumpAndSettle();
          continue;
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      }
      expect(find.byType(DashboardScreen), findsOneWidget);

      // Light mode AppPage Scaffold must sit inside SystemUiOverlayStyle.light.
      final overlayFinder = find.ancestor(
        of: find.byType(Scaffold),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      expect(overlayFinder, findsWidgets);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(overlayFinder.first)
            .value,
        SystemUiOverlayStyle.light,
      );

      // Navigate via compact drawer to Found form.
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.textContaining('मिला:'),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Person mode -> Gender defaults to unselected ("— चुनें —").
      await tester.tap(find.text('व्यक्ति / बच्चा मिला'));
      await tester.pumpAndSettle();
      expect(find.text('— चुनें —'), findsOneWidget);

      // Checking band token 7Q4-XK9 prefills child's age and gender.
      final tokenField = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            (w.decoration?.hintText?.contains('7Q4') ?? false),
      );
      await tester.enterText(tokenField, '7Q4-XK9');
      await tester.ensureVisible(find.text('जाँचें'));
      await tester.tap(find.text('जाँचें'));
      await tester.pumpAndSettle();
      expect(find.text('6', skipOffstage: false), findsWidgets);
      expect(find.text('पुरुष / बालक', skipOffstage: false), findsWidgets);

      // Scroll back up to drawer menu and verify Register -> Thana confirmation dialog.
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('रजिस्टर'),
        ),
      );
      await tester.pumpAndSettle();

      final searchBox = find.byType(TextField).last;
      await tester.enterText(searchBox, 'KP3-F-0001');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('थाने भेजें'));
      await tester.tap(find.text('थाने भेजें'));
      await tester.pumpAndSettle();

      // Confirmation dialog opens; cancelling keeps KP3-F-0001 stored.
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('रद्द करें'));
      await tester.pumpAndSettle();
      expect(find.text('थाने भेजें'), findsOneWidget);

      // Confirming transfers KP3-F-0001 to police.
      await tester.tap(find.text('थाने भेजें'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('थाने भेजें').last);
      await tester.pumpAndSettle();
      final scaffoldEl = tester.element(find.byType(Scaffold).first);
      final l = scaffoldEl.l;
      expect(find.text('थाने भेजें'), findsNothing);
      expect(find.text(l.statusThana), findsOneWidget);
      final moved = ProviderScope.containerOf(
        scaffoldEl,
      ).read(recsProvider).singleWhere((r) => r.id == 'KP3-F-0001');
      expect(moved.status, RecStatus.thana);
      expect(tester.takeException(), isNull);
    },
  );
}
