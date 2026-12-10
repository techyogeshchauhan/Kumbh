import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models.dart';
import '../../domain/verification.dart';

/// One claim being checked. Lives in memory only, so the OTP is never stored.
class VerifySession {
  const VerifySession({
    required this.id,
    required this.lostId,
    required this.foundId,
    this.checklist = const Verification(),
    this.photo,
    this.closed,
  });

  final int id;
  final String lostId;
  final String foundId;
  final Verification checklist;
  final Uint8List? photo;

  /// The found record after a successful handover.
  final Rec? closed;
}

class VerifyController extends Notifier<VerifySession?> {
  int _nextId = 0;

  @override
  VerifySession? build() => null;

  void start(String lostId, String foundId) => state = VerifySession(
    id: ++_nextId,
    lostId: lostId,
    foundId: foundId,
  );

  void cancel() => state = null;

  void update(Verification Function(Verification) change) {
    final s = state!;
    state = VerifySession(
      id: s.id,
      lostId: s.lostId,
      foundId: s.foundId,
      checklist: change(s.checklist),
      photo: s.photo,
    );
  }

  void setPhoto(Uint8List? photo) {
    final s = state!;
    state = VerifySession(
      id: s.id,
      lostId: s.lostId,
      foundId: s.foundId,
      checklist: s.checklist,
      photo: photo,
    );
  }

  Future<void> sendOtp() async {
    final s = state!;
    final otp = await ref.read(repoProvider).sendOtp(s.lostId);
    if (state?.id == s.id) update((v) => v.withOtp(otp));
  }

  Future<void> handOver() async {
    final s = state!;
    final closed = await ref
        .read(repoProvider)
        .handOver(
          lostId: s.lostId,
          foundId: s.foundId,
          verification: s.checklist,
          photo: s.photo,
        );
    state = VerifySession(
      id: s.id,
      lostId: s.lostId,
      foundId: s.foundId,
      closed: closed,
    );
  }
}

final verifyProvider = NotifierProvider<VerifyController, VerifySession?>(
  VerifyController.new,
);
