import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:khoya_paya/app/app.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/app/providers.dart';
import 'package:khoya_paya/app/router.dart';
import 'package:khoya_paya/app/session.dart';
import 'package:khoya_paya/app/tabs.dart';
import 'package:khoya_paya/data/db.dart';
import 'package:khoya_paya/data/photo_picker.dart';
import 'package:khoya_paya/data/photo_store.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/features/account/account_api.dart';
import 'package:khoya_paya/features/account/auth_screen.dart';
import 'package:khoya_paya/features/role/role_screen.dart';
import 'package:khoya_paya/widgets/language_toggle.dart';

import '../helpers.dart';

Future<ProviderContainer> openApp(WidgetTester tester) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final repo = KendraRepository(
    db: AppDb(NativeDatabase.memory()),
    photos: InlinePhotoStore(),
    config: testConfig,
    now: () => baseTime,
    requireStaffIdentity: true,
  );
  addTearDown(repo.db.close);
  await repo.init();
  final container = ProviderContainer(
    overrides: [
      repoProvider.overrideWithValue(repo),
      initialSessionProvider.overrideWithValue(
        const Session(kendraId: 'KP-1', language: Language.en),
      ),
      photoPickerProvider.overrideWithValue((source) async {
        expect(source, ImageSource.camera);
        return onePixel();
      }),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const KhoyaPayaApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Finder field(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TextFormField));

Future<void> checkPasswordToggle(WidgetTester tester) async {
  final input = find.descendant(
    of: field('Password'),
    matching: find.byType(EditableText),
  );
  expect(tester.widget<EditableText>(input).obscureText, isTrue);
  await tester.tap(find.byTooltip('Show password'));
  await tester.pumpAndSettle();
  expect(tester.widget<EditableText>(input).obscureText, isFalse);
  await tester.tap(find.byTooltip('Hide password'));
  await tester.pumpAndSettle();
  expect(tester.widget<EditableText>(input).obscureText, isTrue);
}

void main() {
  test('app routes require the account and role for their workspace', () {
    const local = Session(kendraId: 'KP-1', role: Role.staff, started: true);
    expect(guard(local, '/staff/dash', secure: true), '/auth/staff');
    expect(guard(local, '/public/kendra', secure: true), '/entry');
    expect(guard(local, '/admin', secure: true), '/entry');
    expect(guard(local, '/admin', secure: false), '/staff/dash');

    final central = local.copyWith(
      account: AccountIdentity({
        'id': 'staff',
        'displayName': 'Staff',
        'role': 'central_staff',
        'assignments': ['KP-1'],
        'kendraCases': false,
      }),
    );
    expect(guard(central, '/staff/dash', secure: true), '/account');
    expect(guard(central, '/public/search', secure: true), '/account');
    expect(guard(central, '/admin', secure: true), '/account');

    final kendra = local.copyWith(
      account: AccountIdentity({
        'id': 'kendra-staff',
        'displayName': 'Kendra Staff',
        'role': 'kendra_staff',
        'assignments': ['KP-1'],
        'kendraCases': true,
      }),
    );
    expect(guard(kendra, '/staff/dash', secure: true), isNull);
    expect(
      guard(kendra.copyWith(kendraId: 'KP-2'), '/staff/dash', secure: true),
      '/account',
    );
    expect(guard(kendra, '/auth/staff', secure: true), '/staff/dash');

    final yatri = local.copyWith(
      account: AccountIdentity({
        'id': 'yatri',
        'displayName': 'Yatri',
        'role': 'yatri',
        'assignments': [],
      }),
    );
    expect(guard(yatri, '/public/kendra', secure: true), isNull);
    expect(guard(yatri, '/staff/dash', secure: true), '/public/search');
    expect(
      guard(yatri.copyWith(clearAccount: true), '/account', secure: true),
      '/entry',
    );

    final administrator = local.copyWith(
      account: AccountIdentity({
        'id': 'administrator',
        'displayName': 'Administrator',
        'role': 'super_admin',
        'assignments': [],
      }),
    );
    expect(guard(administrator, '/account', secure: true), '/entry');
  });

  testWidgets('the app entry shows only staff and Yatri authentication', (
    tester,
  ) async {
    final container = await openApp(tester);
    try {
      expect(find.byType(RoleScreen), findsOneWidget);
      expect(
        tester.widget<LanguageToggle>(find.byType(LanguageToggle)).compact,
        isTrue,
      );
      expect(find.text('हिन्दी'), findsOneWidget);
      container.read(routerProvider).go('/admin');
      await tester.pumpAndSettle();
      expect(find.byType(RoleScreen), findsOneWidget);
      expect(find.text('Control room'), findsNothing);
      expect(find.text('Continue as guest'), findsNothing);
      expect(find.text('Staff sign-in'), findsOneWidget);
      expect(find.text('Yatri sign-in / registration'), findsOneWidget);

      await tester.tap(find.text('Staff sign-in'));
      await tester.pumpAndSettle();
      expect(tester.widget<AuthScreen>(find.byType(AuthScreen)).staff, isTrue);
      expect(find.text('Accept staff invitation'), findsNothing);
      expect(find.text('Create a Yatri account'), findsNothing);
      await checkPasswordToggle(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RoleScreen), findsOneWidget);
      await tester.tap(find.text('Yatri sign-in / registration'));
      await tester.pumpAndSettle();
      expect(tester.widget<AuthScreen>(find.byType(AuthScreen)).staff, isFalse);
      expect(find.text('Create a Yatri account'), findsOneWidget);
      expect(find.text('Control room'), findsNothing);
      await checkPasswordToggle(tester);

      await tester.tap(find.text('Create a Yatri account'));
      await tester.pumpAndSettle();
      expect(field('Full name'), findsOneWidget);
      expect(field('Email address'), findsOneWidget);
      expect(field('Six-digit code'), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
      await checkPasswordToggle(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Yatri sign-in'), findsOneWidget);
      expect(field('Full name'), findsNothing);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Send email code'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Forgot password?'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(RoleScreen), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    }
  });

  testWidgets(
    'Yatri registers with an email code and camera photo on one form',
    (tester) async {
      final container = await openApp(tester);
      const email = 'yatri@example.test';
      const password = 'test railway station';
      final actions = <String>[];
      final responses = {
        'start': http.Response('{}', 202),
        'resend': http.Response('{}', 202),
        'verify': http.Response('{"grant":"verified"}', 200),
        'complete': http.Response('{}', 201),
      };
      final expectedBodies = {
        'start': {'email': email},
        'resend': {'email': email},
        'verify': {'email': email, 'code': '123456'},
        'complete': {
          'grant': 'verified',
          'displayName': 'Sample Yatri',
          'password': password,
          'photo': base64Encode(onePixel()),
        },
      };
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      try {
        await http.runWithClient(
          () async {
            await tap(find.text('Yatri sign-in / registration'));
            await tap(find.text('Create a Yatri account'));
            await tester.enterText(field('Full name'), 'Sample Yatri');
            await tester.enterText(field('Email address'), email);
            await tap(find.text('Send email code'));
            await tap(find.text('Resend email code'));
            await tester.enterText(field('Six-digit code'), '123456');
            await tester.enterText(field('Password'), password);

            final submit = find.widgetWithText(
              FilledButton,
              'Create a Yatri account',
            );
            await tap(submit);
            expect(
              find.text('Take a camera photo to continue.'),
              findsOneWidget,
            );
            expect(actions, ['start', 'resend']);

            await tap(find.text('Take a photo'));
            expect(find.text('Retake photo'), findsOneWidget);
            await tap(submit);
            expect(actions, ['start', 'resend', 'verify', 'complete']);
            expect(find.text('Saved. Sign in to continue.'), findsOneWidget);
            expect(find.text('Yatri sign-in'), findsOneWidget);
          },
          () => MockClient((request) async {
            final action = request.url.pathSegments.last;
            actions.add(action);
            expect(request.url.path, '/api/auth/yatri/register/$action');
            expect(jsonDecode(request.body), expectedBodies[action]);
            return responses[action]!;
          }),
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
      }
    },
  );

  testWidgets(
    'Back returns Central Staff from workspace tabs to their account',
    (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AccountApi.storage,
        (_) async => null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          AccountApi.storage,
          null,
        ),
      );
      final container = await openApp(tester);
      try {
        await container.read(sessionProvider.notifier).signedIn({
          'account': {
            'id': 'central-staff',
            'displayName': 'Sample staff',
            'role': 'central_staff',
            'assignments': ['KP-1'],
            'kendraCases': true,
          },
        });
        await tester.pumpAndSettle();
        expect(find.text('Central Staff account'), findsOneWidget);
        await tester.tap(find.text('Open kendra workspace'));
        await tester.pumpAndSettle();
        final register = find.widgetWithText(FilledButton, 'Register a find');
        await tester.ensureVisible(register);
        await tester.tap(register);
        await tester.pumpAndSettle();

        final router = container.read(routerProvider);
        expect(
          router.routeInformationProvider.value.uri.path,
          AppTab.found.path,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          router.routeInformationProvider.value.uri.path,
          AppTab.dash.path,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Central Staff account'), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pump(const Duration(milliseconds: 1));
      }
    },
  );

  test(
    'device case access is scoped and expires when identity stops revalidating',
    () async {
      var now = baseTime;
      final repo = KendraRepository(
        db: AppDb(NativeDatabase.memory()),
        photos: InlinePhotoStore(),
        config: testConfig,
        now: () => now,
        requireStaffIdentity: true,
      );
      addTearDown(repo.db.close);
      await repo.init();
      final found = RecDraft(
        kind: RecKind.found,
        sub: RecSub.item,
        time: now,
        place: 'Near entrance',
        desc: 'Sample item',
        secret: 'Private identifying mark',
      );
      await expectLater(
        repo.register(found, kendra: 'KP-1'),
        throwsA(isA<NotAllowed>()),
      );
      expect(
        (await repo.watchRecs().first).every((rec) => rec.secret == null),
        isTrue,
      );

      repo.setCaseAccess({'KP-1'});
      final (record, _) = await repo.register(found, kendra: 'KP-1');
      expect(
        (await repo.watchRecs().first).any(
          (rec) => rec.id == record.id && rec.secret == found.secret,
        ),
        isTrue,
      );
      await expectLater(
        repo.register(found, kendra: 'KP-2'),
        throwsA(isA<NotAllowed>()),
      );
      await expectLater(repo.reset(), throwsA(isA<NotAllowed>()));

      now = now.add(const Duration(seconds: 46));
      await expectLater(
        repo.register(found, kendra: 'KP-1'),
        throwsA(isA<NotAllowed>()),
      );
      expect(
        (await repo.watchRecs().first).every((rec) => rec.secret == null),
        isTrue,
      );
    },
  );
}
