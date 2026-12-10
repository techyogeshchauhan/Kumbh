import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../app/session.dart';
import '../app/tabs.dart';
import '../app/theme.dart';
import 'common.dart';

Future<void> showWorkspaceSettings(BuildContext context, WidgetRef ref) async {
  final session = ref.read(sessionProvider);
  final initialRole = session.role;
  if (initialRole == null) return;
  final labels = ref.read(labelsProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l = context.l;
  final selection = await showDialog<(Role, String)>(
    context: context,
    builder: (_) => _WorkspaceSettingsDialog(
      initialRole: initialRole,
      initialCentre: session.kendraId,
    ),
  );
  if (selection == null || !context.mounted) return;
  final notifier = ref.read(sessionProvider.notifier);
  try {
    await notifier.setWorkspace(selection.$1, selection.$2);
    if (selection.$1 == Role.staff && selection.$2 != session.kendraId) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.kendraChanged(labels.kendra(selection.$2))),
            duration: const Duration(milliseconds: 2600),
          ),
        );
    }
  } catch (_) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.saveFailed),
          duration: const Duration(milliseconds: 2600),
        ),
      );
  }
}

class _WorkspaceSettingsDialog extends ConsumerStatefulWidget {
  const _WorkspaceSettingsDialog({
    required this.initialRole,
    required this.initialCentre,
  });

  final Role initialRole;
  final String initialCentre;

  @override
  ConsumerState<_WorkspaceSettingsDialog> createState() =>
      _WorkspaceSettingsDialogState();
}

class _WorkspaceSettingsDialogState
    extends ConsumerState<_WorkspaceSettingsDialog> {
  late Role _role;
  late String _centre;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    final kendras = ref.read(kendrasProvider).all;
    _centre = kendras.any((k) => k.id == widget.initialCentre)
        ? widget.initialCentre
        : kendras.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.kp;
    final labels = ref.watch(labelsProvider);
    final roleOptions = [
      _DropdownOption(
        value: Role.staff,
        label: l.roleStaff,
        icon: Icons.badge_outlined,
      ),
      _DropdownOption(
        value: Role.public,
        label: l.rolePublic,
        icon: Icons.groups_outlined,
      ),
    ];
    final centreOptions = [
      for (final k in labels.kendras.all)
        _DropdownOption(
          value: k.id,
          label: labels.kendra(k.id),
          icon: Icons.place_outlined,
        ),
    ];

    return Dialog(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.ganga.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: c.ganga,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.workspaceSettings,
                        style: context.text.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: c.mute),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Divider(height: 20, thickness: 1, color: c.line),
              Labeled(
                label: l.settingsRole,
                child: _SettingsDropdown<Role>(
                  value: _role,
                  options: roleOptions,
                  onChanged: (next) => setState(() => _role = next),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _role == Role.staff
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Labeled(
                          label: l.rKendra,
                          child: _SettingsDropdown<String>(
                            value: _centre,
                            options: centreOptions,
                            onChanged: (next) => setState(() => _centre = next),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l.cancel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop((
                        _role,
                        _role == Role.staff ? _centre : widget.initialCentre,
                      )),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l.saveSettings),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownOption<T> {
  const _DropdownOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

class _SettingsDropdown<T> extends StatelessWidget {
  const _SettingsDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<_DropdownOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.kp;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final menuBg = isDark ? Color.lerp(c.card, Colors.white, .08)! : c.card;

    return DropdownButtonFormField<T>(
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      menuMaxHeight: 300,
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      dropdownColor: menuBg,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.mute),
      style: context.text.bodyMedium!.copyWith(color: c.ink),
      selectedItemBuilder: (context) => [
        for (final option in options)
          Row(
            children: [
              Icon(option.icon, size: 19, color: c.ganga),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium!.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
      ],
      items: [
        for (final option in options)
          DropdownMenuItem<T>(
            value: option.value,
            child: Row(
              children: [
                Icon(
                  option.icon,
                  size: 19,
                  color: option.value == value ? c.ganga : c.mute,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium!.copyWith(
                      color: option.value == value ? c.ganga : c.ink,
                      fontWeight: option.value == value
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
                if (option.value == value) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_rounded, size: 18, color: c.ganga),
                ],
              ],
            ),
          ),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    );
  }
}
