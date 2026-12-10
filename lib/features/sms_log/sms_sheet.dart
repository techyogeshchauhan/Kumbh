import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/session.dart';
import '../../app/tabs.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/common.dart';

final _visibleSmsProvider = Provider<List<SmsLog>>(
  (ref) => ref.watch(sessionProvider).role == Role.staff
      ? ref.watch(smsProvider).value ?? const []
      : ref.watch(publicSmsProvider),
);

/// Opens the list of simulated messages.
Future<void> showSmsSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (_) => const _SmsSheet(),
);

/// Floating "SMS (डेमो)" button with the number of messages.
class SmsButton extends ConsumerWidget {
  const SmsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(_visibleSmsProvider).length;
    return IconButton(
      tooltip: '${context.l.smsDemo} ($count)',
      onPressed: () => showSmsSheet(context),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.sms_outlined),
      ),
    );
  }
}

class _SmsSheet extends ConsumerWidget {
  const _SmsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = ref.watch(labelsProvider);
    final list = ref.watch(_visibleSmsProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(context.l.smsDemo, style: context.text.titleLarge),
          const SizedBox(height: 8),
          if (list.isEmpty) Muted(context.l.smsEmpty),
          for (final m in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ToneBox(
                child: Gapped(
                  gap: 2,
                  children: [
                    Text(m.body),
                    Muted(context.l.smsMeta(m.to.masked, labels.time(m.at))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
