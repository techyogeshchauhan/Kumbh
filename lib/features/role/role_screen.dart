import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../location/control_room_link.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/ghat_header.dart';
import '../../widgets/language_toggle.dart';

/// Demo login: choose who is using the app. A real deployment needs a police
/// or staff login here.
class RoleScreen extends ConsumerWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.kp;
    final labels = ref.watch(labelsProvider);
    final session = ref.read(sessionProvider.notifier);

    Widget choice(Role role, IconData icon, String title, String hint) =>
        Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: c.line, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => session.setRole(role),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 12,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: role == Role.staff
                        ? c.soft
                        : c.ganga.withValues(alpha: .12),
                    child: Icon(
                      icon,
                      size: 27,
                      color: role == Role.staff ? c.saffronInk : c.ganga,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.titleLarge),
                        Muted(hint),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: c.mute),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const GhatHeader(entrance: true),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Gapped(
                  children: [
                    Labeled(
                      label: l.yourKendraLabel,
                      child: KpDropdown<String>(
                        value: ref.watch(sessionProvider).kendraId,
                        items: [
                          for (final k in ref.watch(kendrasProvider).all)
                            (k.id, labels.kendra(k.id)),
                        ],
                        onChanged: session.setKendra,
                      ),
                    ),
                    choice(
                      Role.staff,
                      Icons.badge_outlined,
                      l.roleStaff,
                      l.roleStaffHint,
                    ),
                    choice(
                      Role.public,
                      Icons.groups_outlined,
                      l.rolePublic,
                      l.rolePublicHint,
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        const LanguageToggle(),
                        OutlinedButton.icon(
                          onPressed: () => openControlRoom(context),
                          icon: const Icon(Icons.map_outlined),
                          label: Text(l.controlRoom),
                        ),
                      ],
                    ),
                    Muted(l.footerNote),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
