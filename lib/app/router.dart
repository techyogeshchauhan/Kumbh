import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bands/bands_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/location/control_room_link.dart';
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

/// Shows the splash screen first, then sends each role to its own screens. A pilgrim can never open a `/staff`
/// page, which is where secret details, racks and the register live.
String? guard(Session session, String location) {
  // The control room authenticates with the server.
  if (location == '/admin') return null;
  if (!session.started) return location == splashPath ? null : splashPath;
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
    sessionProvider.select((s) => (s.started, s.role)),
    (_, _) => changed.value++,
  );
  final router = GoRouter(
    refreshListenable: changed,
    redirect: (_, state) => guard(ref.read(sessionProvider), state.uri.path),
    routes: [
      GoRoute(path: '/admin', builder: (_, _) => const ControlRoomLinkScreen()),
      GoRoute(path: splashPath, builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/', builder: (_, _) => const RoleScreen()),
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
