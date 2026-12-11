import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/providers.dart';
import '../app/session.dart';
import '../app/tabs.dart';
import '../app/theme.dart';
import '../features/sms_log/sms_sheet.dart';
import 'brand_logo.dart';
import 'common.dart';
import 'ghat_header.dart';
import 'demo_footer.dart';
import 'language_toggle.dart';
import 'open_qr.dart';
import 'workspace_settings.dart';

const _maxWidth = 1280.0;

/// Frame of every tab: illustrated header, a tab row that stays on top while
/// scrolling, the page itself, the demo footer and the SMS button.
class AppPage extends ConsumerStatefulWidget {
  const AppPage({super.key, required this.tab, required this.child});

  final AppTab tab;
  final Widget child;

  /// Scrolls the page around [context] back to the top.
  static void scrollToTop(BuildContext context) =>
      Scrollable.of(context, axis: Axis.vertical).position.jumpTo(0);

  @override
  ConsumerState<AppPage> createState() => _AppPageState();
}

class _AppPageState extends ConsumerState<AppPage> {
  bool _drawerOpen = false;

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final home = AppTab.home(tab.role);
    final atHome = tab == home;
    final centralStaffWorkspace =
        tab.role == Role.staff &&
        ref.watch(
          sessionProvider.select((s) => s.account?.role == 'central_staff'),
        );
    final compact =
        MediaQuery.sizeOf(context).width < 760 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    return PopScope(
      canPop:
          (atHome && !centralStaffWorkspace) ||
          context.canPop() ||
          (compact && _drawerOpen),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(atHome && centralStaffWorkspace ? '/account' : home.path);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: context.kp.header,
          drawer: compact ? _NavigationDrawer(current: tab) : null,
          onDrawerChanged: (open) => setState(() => _drawerOpen = open),
          body: SafeArea(
            bottom: false,
            child: Material(
              color: context.kp.bg,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _Header(role: tab.role)),
                  PinnedHeaderSliver(
                    child: _TabRow(current: tab, compact: compact),
                  ),
                  SliverToBoxAdapter(
                    child: _Centered(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: widget.child,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: _Centered(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: DemoFooter(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class _Header extends ConsumerWidget {
  const _Header({required this.role});
  final Role role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = ref.watch(labelsProvider);
    final session = ref.watch(sessionProvider);
    final secure = ref.read(sessionProvider.notifier).secure;
    final wide =
        MediaQuery.sizeOf(context).width >= 1000 &&
        MediaQuery.textScalerOf(context).scale(16) <= 20;
    return GhatHeader(
      subtitle: wide
          ? null
          : role == Role.staff
          ? labels.kendra(session.kendraId)
          : context.l.rolePublic,
      actions: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (wide) ...[
            if (!secure) _RoleSwitch(role: role),
            const SizedBox(width: 8),
            if (role == Role.staff)
              const SizedBox(width: 224, child: _KendraPicker()),
            const SizedBox(width: 8),
          ],
          const LanguageToggle(color: Colors.white),
          if (!secure)
            IconButton(
              tooltip: context.l.workspaceSettings,
              onPressed: () => showWorkspaceSettings(context, ref),
              color: Colors.white,
              icon: const Icon(Icons.settings_outlined),
            ),
          if (secure)
            IconButton(
              tooltip: session.account == null
                  ? context.l.accountYatriLogin
                  : context.l.accountTitle,
              onPressed: () {
                if (session.account == null) {
                  context.go('/entry');
                } else if (session.account?.role == 'central_staff') {
                  context.go('/account');
                } else {
                  context.push('/account');
                }
              },
              color: Colors.white,
              icon: const Icon(Icons.account_circle_outlined),
            ),
        ],
      ),
    );
  }
}

class _RoleSwitch extends ConsumerWidget {
  const _RoleSwitch({required this.role});

  final Role role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget button(Role r, String label) {
      final on = r == role;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: on
                ? null
                : () => ref.read(sessionProvider.notifier).setRole(r),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                label,
                style: context.text.titleSmall!.copyWith(
                  color: on ? KpColors.light.saffronInk : Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Role.staff, context.l.roleStaff),
          button(Role.public, context.l.rolePublic),
        ],
      ),
    );
  }
}

class _KendraPicker extends ConsumerWidget {
  const _KendraPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const ink = KpColors.markInk;
    final labels = ref.watch(labelsProvider);
    final identity = ref.watch(sessionProvider.select((s) => s.account));
    final secure = ref.read(sessionProvider.notifier).secure;
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: ref.watch(sessionProvider.select((s) => s.kendraId)),
          dropdownColor: Colors.white,
          iconEnabledColor: ink,
          style: context.text.bodyMedium!.copyWith(color: ink),
          items: [
            for (final k in ref.watch(kendrasProvider).all)
              if (!secure || (identity?.assignments.contains(k.id) ?? false))
                DropdownMenuItem(
                  value: k.id,
                  child: Text(
                    labels.kendraName(k),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          ],
          onChanged: (id) {
            ref.read(sessionProvider.notifier).setKendra(id!);
            toast(context, context.l.kendraChanged(labels.kendra(id)));
          },
        ),
      ),
    );
  }
}

class _NavigationDrawer extends ConsumerWidget {
  const _NavigationDrawer({required this.current});

  final AppTab current;

  IconData _icon(AppTab tab) => switch (tab) {
    AppTab.dash => Icons.dashboard_outlined,
    AppTab.found => Icons.add_box_outlined,
    AppTab.lost || AppTab.preport => Icons.note_add_outlined,
    AppTab.match => Icons.compare_arrows_rounded,
    AppTab.verify => Icons.verified_user_outlined,
    AppTab.recs => Icons.list_alt_rounded,
    AppTab.band => Icons.qr_code_2_rounded,
    AppTab.psearch => Icons.search,
    AppTab.ptrack => Icons.manage_search_rounded,
    AppTab.pkendra => Icons.place_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kp;
    final l = context.l;
    final staff = current.role == Role.staff;
    final matches = staff ? ref.watch(candidatesProvider).length : 0;
    final width = MediaQuery.sizeOf(context).width;
    final scaffold = Scaffold.of(context);
    return Drawer(
      semanticLabel: l.navigation,
      width: (width * .83).clamp(0.0, 320.0),
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ColoredBox(
            color: c.header,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    const BrandLogo(size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.appTitle,
                            style: context.text.titleLarge!.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            staff ? l.roleStaff : l.rolePublic,
                            style: context.text.bodySmall!.copyWith(
                              color: const Color(0xFFFFE7B5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: scaffold.closeDrawer,
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                children: [
                  for (final tab in AppTab.of(current.role))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: ListTile(
                        selected: tab == current,
                        selectedTileColor: c.ganga.withValues(alpha: .13),
                        selectedColor: c.ganga,
                        iconColor: c.mute,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        minTileHeight: 48,
                        minLeadingWidth: 24,
                        horizontalTitleGap: 12,
                        leading: Icon(_icon(tab), size: 22),
                        title: Text(
                          tab.label(l),
                          style: context.text.titleSmall!.copyWith(
                            color: tab == current ? c.ganga : c.ink,
                          ),
                        ),
                        trailing: tab == AppTab.match && matches > 0
                            ? CountBadge(matches, color: KpColors.light.ganga)
                            : null,
                        onTap: () {
                          scaffold.closeDrawer();
                          if (tab != current) context.go(tab.path);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabRow extends ConsumerStatefulWidget {
  const _TabRow({required this.current, required this.compact});

  final bool compact;

  final AppTab current;

  @override
  ConsumerState<_TabRow> createState() => _TabRowState();
}

class _TabRowState extends ConsumerState<_TabRow> {
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tab = _currentKey.currentContext;
      if (tab == null) return;
      // Moves only the tab row, never the page behind it.
      Scrollable.of(
        tab,
        axis: Axis.horizontal,
      ).position.ensureVisible(tab.findRenderObject()!, alignment: .5);
    });
  }

  Widget _tab(AppTab t, int matches) {
    final c = context.kp;
    final on = t == widget.current;
    return Semantics(
      key: on ? _currentKey : null,
      button: true,
      selected: on,
      child: InkWell(
        onTap: on ? null : () => context.go(t.path),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: on ? c.soft : null,
            border: Border(
              bottom: BorderSide(
                color: on ? c.saffron : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            spacing: 6,
            children: [
              Text(
                t.label(context.l),
                style: context.text.titleSmall!.copyWith(
                  color: on ? c.ink : c.mute,
                ),
              ),
              if (t == AppTab.match && matches > 0)
                CountBadge(matches, color: KpColors.light.red),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.current.role;
    final matches = role == Role.staff
        ? ref.watch(candidatesProvider).length
        : 0;
    return Material(
      color: context.kp.card,
      shape: Border(bottom: BorderSide(color: context.kp.line)),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Row(
              children: [
                Expanded(
                  child: widget.compact
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Tooltip(
                            message: context.l.navigation,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: Scaffold.of(context).openDrawer,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.menu_rounded, size: 21),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          widget.current.label(context.l),
                                          style: context.text.titleSmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final t in AppTab.of(role)) _tab(t, matches),
                            ],
                          ),
                        ),
                ),
                if (role == Role.staff)
                  IconButton(
                    tooltip: context.l.scan,
                    onPressed: () => scanAndOpen(context),
                    icon: const Icon(Icons.qr_code_scanner),
                  ),
                const SmsButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
