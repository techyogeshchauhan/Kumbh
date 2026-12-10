import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/verification.dart';

import '../helpers.dart';

void main() {
  const passed = Verification(
    otp: '4821',
    otpInput: '4821',
    secretOk: true,
    ident: IdentMethod.child,
    idType: IdType.aadhaar,
    idLast4: '4417',
    officer: 'SI नेगी, बैज 2231',
    supervisor: 'CO रावत',
  );

  test('a fresh checklist blocks handover', () {
    expect(const Verification().check(foundItem()).canHandOver, isFalse);
    expect(const Verification().check(foundPerson()).canHandOver, isFalse);
  });

  test('all steps passed allows handover', () {
    expect(passed.check(foundItem()).canHandOver, isTrue);
    expect(passed.check(foundPerson()).canHandOver, isTrue);
  });

  group('OTP', () {
    test('wrong OTP fails', () {
      final c = passed.copyWith(otpInput: '4822').check(foundItem());
      expect(c.otp, isFalse);
      expect(c.canHandOver, isFalse);
    });

    test('typing nothing before an OTP was sent does not pass', () {
      const v = Verification(otpInput: '');
      expect(v.check(foundItem()).otp, isFalse);
    });

    test('sending a new OTP invalidates what was typed for the old one', () {
      final v = passed.withOtp('1111');
      expect(v.otpInput, '');
      expect(v.check(foundItem()).otp, isFalse);
    });
  });

  group('identity', () {
    test('item: secret answer mismatch or unanswered blocks', () {
      expect(
        passed.copyWith(secretOk: false).check(foundItem()).canHandOver,
        isFalse,
      );
      const unanswered = Verification(
        otp: '4821',
        otpInput: '4821',
        ident: IdentMethod.photo,
        idType: IdType.voter,
        idLast4: '4417',
        officer: 'SI नेगी',
      );
      expect(unanswered.check(foundItem()).canHandOver, isFalse);
      // The same checklist is enough for a person: ident is what counts there.
      expect(unanswered.check(foundPerson()).canHandOver, isTrue);
    });

    test('person: needs one identification method, secretOk is irrelevant', () {
      const v = Verification(
        otp: '4821',
        otpInput: '4821',
        secretOk: true,
        idType: IdType.voter,
        idLast4: '4417',
        officer: 'SI नेगी',
      );
      expect(v.check(foundPerson()).identity, isFalse);
    });
  });

  test('ID proof needs a type and exactly four digits', () {
    for (final bad in ['', '441', '44170', '44a7', '123456784417']) {
      expect(
        passed.copyWith(idLast4: bad).check(foundItem()).idProof,
        isFalse,
        reason: bad,
      );
    }
    const noType = Verification(idLast4: '4417');
    expect(noType.check(foundItem()).idProof, isFalse);
  });

  group('officer', () {
    test('a name of two letters or only spaces is not enough', () {
      expect(
        passed.copyWith(officer: 'SI').check(foundItem()).officer,
        isFalse,
      );
      expect(
        passed.copyWith(officer: '     ').check(foundItem()).officer,
        isFalse,
      );
    });

    test('purse, mobile and jewellery also need a senior officer', () {
      final v = passed.copyWith(supervisor: '');
      for (final cat in ItemCat.values) {
        expect(
          v.check(foundItem(cat: cat)).officer,
          !{ItemCat.purse, ItemCat.mobile, ItemCat.jewel}.contains(cat),
          reason: cat.name,
        );
      }
      expect(v.check(foundPerson()).officer, isTrue);
    });
  });
}
