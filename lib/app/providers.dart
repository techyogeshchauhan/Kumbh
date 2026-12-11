import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository.dart';
import '../domain/kendras.dart';
import '../domain/matching.dart';
import '../domain/models.dart';
import '../domain/public_view.dart';
import 'labels.dart';
import 'session.dart';

/// Opened in `main()` before the first frame.
final repoProvider = Provider<KendraRepository>(
  (_) => throw UnimplementedError('override repoProvider'),
);

final _kendrasStreamProvider = StreamProvider<KendraDirectory>(
  (ref) => ref.watch(repoProvider).watchKendras(),
);

final kendrasProvider = Provider<KendraDirectory>(
  (ref) =>
      ref.watch(_kendrasStreamProvider).value ??
      ref.watch(repoProvider).kendras,
);

final labelsProvider = Provider<Labels>(
  (ref) => Labels(
    ref.watch(sessionProvider.select((s) => s.language)),
    ref.watch(kendrasProvider),
  ),
);

final configProvider = Provider<AppConfig>(
  (ref) => ref.watch(repoProvider).config,
);

final recsStreamProvider = StreamProvider<List<Rec>>((ref) {
  ref.watch(sessionProvider.select((s) => s.account?.assignments.join(',')));
  return ref.watch(repoProvider).watchRecs();
});

/// The whole register. Staff screens only.
final recsProvider = Provider<List<Rec>>(
  (ref) => ref.watch(recsStreamProvider).value ?? const [],
);

final bandsProvider = StreamProvider<List<Band>>((ref) {
  ref.watch(sessionProvider.select((s) => s.account?.assignments.join(',')));
  return ref.watch(repoProvider).watchBands();
});

final smsProvider = StreamProvider<List<SmsLog>>((ref) {
  ref.watch(sessionProvider.select((s) => s.account?.assignments.join(',')));
  return ref.watch(repoProvider).watchSms();
});

/// Messages a pilgrim may see in the demo: those about reports filed in
/// pilgrim mode. Band messages name a found child, so they stay out.
final publicSmsProvider = Provider<List<SmsLog>>(
  (ref) => [
    for (final s in ref.watch(smsProvider).value ?? const <SmsLog>[])
      if (s.reportId?.startsWith('$webKendra-') ?? false) s,
  ],
);

final candidatesProvider = Provider<List<MatchPair>>(
  (ref) =>
      MatchEngine(ref.watch(kendrasProvider))
          .candidates(ref.watch(recsProvider)),
);

/// What pilgrims see: already stripped of everything private.
final publicFoundProvider = Provider<List<PublicFound>>(
  (ref) => [for (final r in ref.watch(recsProvider)) ?PublicFound.of(r)],
);

/// Current time, refreshed so that "x minutes since" keeps moving.
class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(repoProvider).now;
    final timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => state = clock(),
    );
    ref.onDispose(timer.cancel);
    return clock();
  }
}

final nowProvider = NotifierProvider.autoDispose<NowNotifier, DateTime>(
  NowNotifier.new,
);
