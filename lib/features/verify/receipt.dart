import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../domain/qr_payload.dart';
import '../../widgets/common.dart';
import '../../widgets/qr_tag.dart';

/// Handover receipt of a returned record.
class Receipt extends ConsumerWidget {
  const Receipt(this.found, {super.key});

  final Rec found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final labels = ref.watch(labelsProvider);
    final hand = found.hand!;
    final supervisor = hand.supervisor ?? '';
    return QrTag(
      code: QrPayload.receipt(found.id, found.matchId!),
      heading: l.vReceipt(found.id),
      lines: [
        labels.title(found),
        l.vReceiptTo(
          labels.receiver(hand),
          l.idTypeName((hand.idType ?? IdType.other).name),
          hand.idLast4,
        ),
        [
          l.vReceiptOfficer(hand.officer),
          if (supervisor.isNotEmpty) l.vReceiptSupervisor(supervisor),
        ].join(' · '),
        '${labels.time(hand.at)} · ${labels.kendra(found.kendra)}',
      ],
    );
  }
}

/// Highlighted secret details, for staff to compare with the answer.
class SecretMark extends StatelessWidget {
  const SecretMark(this.secret, {super.key});

  final String? secret;

  @override
  Widget build(BuildContext context) {
    final text = secret ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: KpColors.markBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text.isEmpty ? context.l.vSecretNone : text,
        style: context.text.bodyMedium!.copyWith(color: KpColors.markInk),
      ),
    );
  }
}
