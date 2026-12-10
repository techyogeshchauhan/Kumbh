import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/domain/ids.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/qr_payload.dart';

void main() {
  group('record ids', () {
    test('per kendra and kind, four digits', () {
      const ids = ['KP1-F-0001', 'KP1-F-0002', 'KP1-F-0003', 'KP1-L-0001'];
      expect(nextRecordId('KP-1', RecKind.found, ids), 'KP1-F-0004');
      expect(nextRecordId('KP-1', RecKind.lost, ids), 'KP1-L-0002');
      expect(nextRecordId('KP-2', RecKind.lost, ids), 'KP2-L-0001');
      expect(nextRecordId('WEB', RecKind.lost, ids), 'WEB-L-0001');
    });

    test('KP-1 and KP-10 do not share a counter', () {
      expect(
        nextRecordId('KP-1', RecKind.found, ['KP10-F-0007']),
        'KP1-F-0001',
      );
    });

    test('never reuses an id when there is a gap', () {
      expect(
        nextRecordId('KP-1', RecKind.found, ['KP1-F-0001', 'KP1-F-0005']),
        'KP1-F-0006',
      );
    });
  });

  group('rack', () {
    test('valuables go to the safe, others to R-1..R-12', () {
      for (final c in [ItemCat.purse, ItemCat.mobile, ItemCat.jewel]) {
        expect(rackFor(c, 5), safeRack);
      }
      expect(rackFor(ItemCat.bag, 0), 'R-1');
      expect(rackFor(ItemCat.bag, 11), 'R-12');
      expect(rackFor(ItemCat.bag, 12), 'R-1');
    });
  });

  group('band token', () {
    test('looks like ABC-123 without confusing characters', () {
      final rnd = Random(1);
      for (var i = 0; i < 500; i++) {
        expect(
          newBandToken(const {}, rnd),
          matches(RegExp(r'^[A-HJKMNP-Z2-9]{3}-[A-HJKMNP-Z2-9]{3}$')),
        );
      }
    });

    test('skips tokens already issued', () {
      final first = newBandToken(const {}, Random(7));
      expect(newBandToken({first}, Random(7)), isNot(first));
    });

    test('typed tokens are normalised', () {
      expect(normalizeToken(' 7q4-xk9 '), '7Q4-XK9');
      expect(normalizeToken('7q4xk9'), '7Q4-XK9');
      expect(normalizeToken('hello'), 'HELLO');
    });
  });

  test('OTP is always four digits', () {
    final rnd = Random(3);
    for (var i = 0; i < 500; i++) {
      expect(newOtp(rnd), matches(RegExp(r'^[1-9]\d{3}$')));
    }
  });

  group('QR payloads', () {
    test('round trip', () {
      expect(
        QrPayload.parse(QrPayload.record('KP1-F-0004').encode()),
        QrPayload.record('KP1-F-0004'),
      );
      expect(
        QrPayload.parse(QrPayload.band('7Q4-XK9').encode()),
        QrPayload.band('7Q4-XK9'),
      );
      expect(
        QrPayload.parse(QrPayload.receipt('KP1-F-0001', 'KP2-L-0001').encode()),
        QrPayload.receipt('KP1-F-0001', 'KP2-L-0001'),
      );
    });

    test('uses the prototype formats', () {
      expect(QrPayload.record('KP1-F-0004').encode(), 'KP27:KP1-F-0004');
      expect(QrPayload.band('7Q4-XK9').encode(), 'KP27:7Q4-XK9');
      expect(
        QrPayload.receipt('KP1-F-0001', 'KP2-L-0001').encode(),
        'KP27-RCPT:KP1-F-0001:KP2-L-0001',
      );
    });

    test('a bare id or token typed by hand also works', () {
      expect(QrPayload.parse('kp1-f-0004'), QrPayload.record('KP1-F-0004'));
      expect(QrPayload.parse('7q4xk9'), QrPayload.band('7Q4-XK9'));
      expect(QrPayload.parse('web-l-0001'), QrPayload.record('WEB-L-0001'));
    });

    test('foreign QR codes are rejected', () {
      for (final s in ['', 'https://example.com', 'upi://pay?pa=x', 'KP27:']) {
        expect(QrPayload.parse(s), isNull, reason: s);
      }
    });
  });
}
