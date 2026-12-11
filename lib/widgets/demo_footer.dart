import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/providers.dart';
import '../app/session.dart';
import '../app/tabs.dart';
import '../app/theme.dart';
import '../features/verify/verify_controller.dart';
import 'common.dart';

/// "Sample data" label and the demo reset, at the end of every page.
class DemoFooter extends ConsumerWidget {
  const DemoFooter({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.resetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          RedButton(
            label: l.resetDemo,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(repoProvider).reset();
    ref.read(verifyProvider.notifier).cancel();
    if (!context.mounted) return;
    toast(context, l.resetDone);
    final role = ref.read(sessionProvider).role;
    if (role != null) context.go(AppTab.home(role).path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Gapped(
    gap: 10,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: context.kp.soft,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          context.l.sampleData,
          style: context.text.labelSmall!.copyWith(
            color: context.kp.saffronInk,
          ),
        ),
      ),
      Muted(context.l.footerNote),
      if (!ref.read(sessionProvider.notifier).secure)
        RedButton(
          label: context.l.resetDemo,
          onPressed: () => _reset(context, ref),
        ),
    ],
  );
}
