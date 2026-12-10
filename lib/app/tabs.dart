import '../l10n/gen/app_l10n.dart';

enum Role { staff, public }

/// Every tab of the app, in the prototype's order.
enum AppTab {
  dash(Role.staff, '/staff/dash'),
  found(Role.staff, '/staff/found'),
  lost(Role.staff, '/staff/lost'),
  match(Role.staff, '/staff/match'),
  verify(Role.staff, '/staff/verify'),
  recs(Role.staff, '/staff/recs'),
  band(Role.staff, '/staff/band'),
  psearch(Role.public, '/public/search'),
  preport(Role.public, '/public/report'),
  ptrack(Role.public, '/public/track'),
  pkendra(Role.public, '/public/kendra');

  const AppTab(this.role, this.path);

  final Role role;
  final String path;

  static List<AppTab> of(Role role) =>
      values.where((t) => t.role == role).toList();

  static AppTab home(Role role) => of(role).first;

  String label(AppL10n l) => switch (this) {
    dash => l.tabDash,
    found => l.tabFound,
    lost => l.tabLost,
    match => l.tabMatch,
    verify => l.tabVerify,
    recs => l.tabRecs,
    band => l.tabBand,
    psearch => l.tabPSearch,
    preport => l.tabPReport,
    ptrack => l.tabPTrack,
    pkendra => l.tabPKendra,
  };
}
