import 'models.dart';

/// How staff made sure that a person belongs with the claimant.
enum IdentMethod { band, child, photo }

/// Which of the four required steps have passed.
class VerificationCheck {
  const VerificationCheck({
    required this.otp,
    required this.identity,
    required this.idProof,
    required this.officer,
  });

  final bool otp;
  final bool identity;
  final bool idProof;
  final bool officer;

  bool get canHandOver => otp && identity && idProof && officer;
}

/// The handover checklist while staff fill it in. See CLAUDE.md §6.
class Verification {
  const Verification({
    this.otp,
    this.otpInput = '',
    this.secretOk,
    this.ident,
    this.idType,
    this.idLast4 = '',
    this.officer = '',
    this.supervisor = '',
  });

  /// The OTP that was sent, null until then. Kept in memory only.
  final String? otp;
  final String otpInput;

  /// Items: did the claimant know the secret details? Null until asked.
  final bool? secretOk;

  /// Persons only.
  final IdentMethod? ident;
  final IdType? idType;
  final String idLast4;
  final String officer;
  final String supervisor;

  VerificationCheck check(Rec found) => VerificationCheck(
    otp: otp != null && otpInput == otp,
    identity: found.isPerson ? ident != null : secretOk == true,
    idProof: idType != null && RegExp(r'^\d{4}$').hasMatch(idLast4),
    officer:
        officer.trim().length > 2 &&
        (!found.isValuable || supervisor.trim().length > 2),
  );

  /// A new OTP replaces the old one and whatever was typed for it.
  Verification withOtp(String otp) => Verification(
    otp: otp,
    secretOk: secretOk,
    ident: ident,
    idType: idType,
    idLast4: idLast4,
    officer: officer,
    supervisor: supervisor,
  );

  Verification copyWith({
    String? otpInput,
    bool? secretOk,
    IdentMethod? ident,
    IdType? idType,
    String? idLast4,
    String? officer,
    String? supervisor,
  }) => Verification(
    otp: otp,
    otpInput: otpInput ?? this.otpInput,
    secretOk: secretOk ?? this.secretOk,
    ident: ident ?? this.ident,
    idType: idType ?? this.idType,
    idLast4: idLast4 ?? this.idLast4,
    officer: officer ?? this.officer,
    supervisor: supervisor ?? this.supervisor,
  );
}
