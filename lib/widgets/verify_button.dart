import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/tabs.dart';
import '../domain/matching.dart';
import '../features/verify/verify_controller.dart';
import 'common.dart';

/// Starts the handover checklist for a suggested pair.
class VerifyButton extends ConsumerWidget {
  const VerifyButton(this.pair, {super.key, this.primary = false});

  final MatchPair pair;
  final bool primary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void start() {
      ref.read(verifyProvider.notifier).start(pair.lost.id, pair.found.id);
      context.go(AppTab.verify.path);
    }

    return primary
        ? FilledButton(onPressed: start, child: Text(context.l.verifyStart))
        : OutlinedButton(onPressed: start, child: Text(context.l.verifyShort));
  }
}
