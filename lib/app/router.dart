import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/account_screen.dart';
import '../features/account/auth_screen.dart';
import '../features/bands/bands_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/location/yatri_screen.dart';
import '../features/found/found_screen.dart';
import '../features/lost/lost_screen.dart';
import '../features/matches/matches_screen.dart';
import '../features/public/public_screens.dart';
import '../features/register/record_screen.dart';
import '../features/register/register_screen.dart';
import '../features/role/role_screen.dart';
import '../features/scan/scan_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/verify/verify_screen.dart';
import '../widgets/open_qr.dart';
import '../widgets/rec_form.dart';
import 'session.dart';
import 'tabs.dart';

const splashPath = '/splash';

/// Routes signed-in app users to the screens for their account and assignments.
String? guard(Session session, String location, {bool secure = false}) {
  if (!secure && !session.started) {
    return location == splashPath ? null : splashPath;
  }
  if (secure) {
    final account = session.account;
    final isYatri = account?.role == 'yatri';
    final isStaff =
        account?.role == 'central_staff' || account?.role == 'kendra_staff';
    if (!isYatri && !isStaff) {
      if (location == '/entry' ||
          location == '/auth/staff' ||
          location == '/auth/yatri') {
        return null;
      }
      if (location.startsWith('/staff/')) return '/auth/staff';
      return '/entry';
    }
    final canOpenKendra =
        isStaff &&
        account!.kendraCases &&
        account.assignments.contains(session.kendraId);
    if (location == '/account' ||
        (isYatri && location.startsWith('/public/')) ||
        (canOpenKendra && location.startsWith('/staff/'))) {
      return null;
    }
    if (isYatri) return AppTab.home(Role.public).path;
    if (account?.role == 'kendra_staff' && canOpenKendra) {
      return AppTab.home(Role.staff).path;
    }
    return '/account';
  }
  final role = session.role;
  if (role == null) return location == '/' ? null : '/';
  return location.startsWith('/${role.name}/') ? null : AppTab.home(role).path;
}

Widget _screen(AppTab tab, GoRouterState state) => switch (tab) {
  AppTab.dash => const DashboardScreen(),
  AppTab.found => FoundScreen(prefill: state.extra as PersonPrefill?),
  AppTab.lost || AppTab.preport => LostScreen(tab: tab),
  AppTab.match => const MatchesScreen(),
  AppTab.verify => const VerifyScreen(),
  AppTab.recs => const RegisterScreen(),
  AppTab.band => BandsScreen(token: state.uri.queryParameters['token']),
  AppTab.psearch => const PublicSearchScreen(),
  AppTab.ptrack => const PublicTrackScreen(),
  AppTab.pkendra => const YatriKendraScreen(),
};

final routerProvider = Provider<GoRouter>((ref) {
  final changed = ValueNotifier(0);
  ref.listen(
    sessionProvider.select(
      (s) => (
        s.started,
        s.role,
        s.kendraId,
        s.account?.role,
        s.account?.kendraCases,
        s.account?.assignments.contains(s.kendraId),
      ),
    ),
    (_, _) => changed.value++,
  );
  final router = GoRouter(
    refreshListenable: changed,
    redirect: (_, state) => guard(
      ref.read(sessionProvider),
      state.uri.path,
      secure: ref.read(sessionProvider.notifier).secure,
    ),
    routes: [
      GoRoute(path: splashPath, builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/', builder: (_, _) => const RoleScreen()),
      GoRoute(path: '/entry', builder: (_, _) => const RoleScreen()),
      GoRoute(path: '/auth/yatri', builder: (_, _) => const AuthScreen()),
      GoRoute(
        path: '/auth/staff',
        builder: (_, _) => const AuthScreen(staff: true),
      ),
      GoRoute(path: '/account', builder: (_, _) => const AccountScreen()),
      for (final tab in AppTab.values)
        GoRoute(
          path: tab.path,
          pageBuilder: (_, state) =>
              NoTransitionPage(key: state.pageKey, child: _screen(tab, state)),
        ),
      GoRoute(path: scanPath, builder: (_, _) => const ScanScreen()),
      GoRoute(
        path: recordPath(':id'),
        builder: (_, state) => RecordScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    changed.dispose();
  });
  return router;
});
