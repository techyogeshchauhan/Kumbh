import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../app/session.dart';
import '../app/theme.dart';
import '../domain/ids.dart';
import '../domain/models.dart';
import '../features/sms_log/sms_sheet.dart';
import 'common.dart';

/// The child behind a band token, with the parent's number masked. Staff only.
class BandInfo extends ConsumerWidget {
  const BandInfo(this.token, {super.key, this.onRegister});

  final String token;

  /// Shows "केंद्र पर दर्ज करें" when set.
  final ValueChanged<Band>? onRegister;

  Future<void> _alert(BuildContext context, WidgetRef ref, Band band) async {
    await ref
        .read(repoProvider)
        .alertFamily(band, kendra: ref.read(sessionProvider).kendraId);
    if (!context.mounted) return;
    toast(context, context.l.bandAlertToast);
    await showSmsSheet(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final bands = ref.watch(bandsProvider).value;
    if (bands == null) return const SizedBox.shrink();
    final wanted = normalizeToken(token);
    final band = bands.where((b) => b.token == wanted).firstOrNull;
    if (band == null) {
      return ToneBox(tone: BoxTone.warn, child: Text(l.bandUnknown));
    }
    return ToneBox(
      tone: BoxTone.ok,
      child: Gapped(
        gap: 4,
        children: [
          Text(
            l.bandFound(band.child, band.age),
            style: context.text.titleMedium,
          ),
          Text(l.bandFoundParent(band.parent, band.mobile.masked)),
          const SizedBox(height: 2),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => _alert(context, ref, band),
                child: Text(l.bandAlert),
              ),
              if (onRegister != null)
                OutlinedButton(
                  onPressed: () => onRegister!(band),
                  child: Text(l.bandRegister),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
