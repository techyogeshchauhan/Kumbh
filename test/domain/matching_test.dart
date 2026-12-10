import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/data/seed.dart';
import 'package:khoya_paya/domain/matching.dart';
import 'package:khoya_paya/domain/models.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2027, 3, 6, 12);
  final seed = buildSeed(now, testPhoneKey, Language.hi);
  final matcher = MatchEngine(testKendras);
  Rec rec(String id) => seed.recs.singleWhere((r) => r.id == id);
  MatchScore? score(String lost, String found) =>
      matcher.score(rec(lost), rec(found));

  group('seed cases (expected values come from running the prototype JS)', () {
    test('red VIP bag <-> Sunita Devi is 99', () {
      final m = score('KP2-L-0001', 'KP1-F-0001')!;
      expect(m.value, 99);
      expect(m.reasons, [
        MatchReason.category,
        MatchReason.color,
        MatchReason.words,
        MatchReason.time,
        MatchReason.place,
      ]);
      expect(m.words.take(3), ['लाल', 'अटैची', 'vip']);
    });

    test('blue Redmi <-> Ramesh Kumar is 99', () {
      final m = score('KP1-L-0001', 'KP2-F-0001')!;
      expect(m.value, 99);
      expect(m.words.take(3), ['redmi', 'फ़ोन', 'कवर']);
    });

    test('boy "छोटू" <-> Mahendra Singh is 90', () {
      final m = score('KP6-L-0001', 'KP1-F-0003')!;
      expect(m.value, 90);
      expect(m.reasons, [
        MatchReason.age,
        MatchReason.words,
        MatchReason.time,
        MatchReason.place,
      ]);
    });

    test('gold earring <-> Anita Rawat is 88', () {
      expect(score('KP9-L-0001', 'KP9-F-0001')!.value, 88);
    });

    test('same QR band token is exactly 100', () {
      final m = score('KP2-L-0002', 'KP2-F-0002')!;
      expect(m.value, 100);
      expect(m.reasons, [MatchReason.token]);
    });

    test('brown purse does not match the black purse', () {
      final m = score('KP8-L-0001', 'KP1-F-0002')!;
      expect(m.value, lessThan(MatchRules.showAt));
      expect(
        matcher.candidates(seed.recs).any((p) => p.lost.id == 'KP8-L-0001'),
        isFalse,
      );
    });

    test('red bag vs nine-day-old green backpack is 20, not a candidate', () {
      expect(score('KP2-L-0001', 'KP3-F-0001')!.value, 20);
    });

    test('candidate list: only open x stored, best first', () {
      expect(
        matcher.candidates(seed.recs).map((p) => (p.lost.id, p.score.value)),
        [
          ('KP2-L-0001', 99),
          ('KP1-L-0001', 99),
          ('KP6-L-0001', 90),
          ('KP9-L-0001', 88),
        ],
      );
    });
  });

  group('item rules', () {
    test('item against person is null', () {
      expect(matcher.score(lostItem(), foundPerson()), isNull);
    });

    test('different category is null', () {
      expect(
        matcher.score(lostItem(cat: ItemCat.bag), foundItem(cat: ItemCat.keys)),
        isNull,
      );
    });

    test('category 40 + colour 20 + time 10 + place 10', () {
      expect(matcher.score(lostItem(), foundItem())!.value, 80);
      expect(
        matcher.score(lostItem(), foundItem(color: ItemColor.blue))!.value,
        60,
      );
    });

    test('missing colour on both sides is not a colour match', () {
      final m = matcher.score(lostItem(color: null), foundItem(color: null))!;
      expect(m.value, 60);
      expect(m.reasons, isNot(contains(MatchReason.color)));
    });
  });

  group('person rules', () {
    test('gender mismatch is null', () {
      expect(
        matcher.score(
          lostPerson(gender: Gender.f),
          foundPerson(gender: Gender.m),
        ),
        isNull,
      );
    });

    test('age bands: <=2 is +30, <=6 is +10, >6 is null', () {
      int? at(int age) =>
          matcher.score(lostPerson(age: 10), foundPerson(age: age))?.value;
      expect(at(12), 15 + 30 + 10 + 10);
      expect(at(13), 15 + 10 + 10 + 10);
      expect(at(16), 15 + 10 + 10 + 10);
      expect(at(17), isNull);
    });

    test('unknown age gives no age points but is not rejected', () {
      expect(
        matcher.score(lostPerson(age: null), foundPerson(age: 10))!.value,
        35,
      );
    });

    test('equal token wins even over a gender or age mismatch', () {
      final m = matcher.score(
        lostPerson(age: 6, gender: Gender.f, token: '7Q4-XK9'),
        foundPerson(age: 40, gender: Gender.m, token: '7Q4-XK9'),
      )!;
      expect(m.value, 100);
    });

    test('empty tokens are never equal', () {
      final m = matcher.score(lostPerson(token: ''), foundPerson(token: ''))!;
      expect(m.value, lessThan(100));
    });
  });

  group('words', () {
    test('stop words and words of two letters or fewer are dropped', () {
      expect(tokenize('लाल रंग का बैग, और एक VIP की tag'), [
        'लाल',
        'बैग',
        'vip',
        'tag',
      ]);
    });

    test('+8 per common word, capped at +25', () {
      int at(String d) =>
          matcher.score(lostItem(desc: d), foundItem(desc: d))!.value - 80;
      expect(at('alpha'), 8);
      expect(at('alpha beta'), 16);
      // Four words would be 32; with the cap the total is clamped to 99.
      final m = matcher.score(
        lostItem(color: null, desc: 'alpha beta gamma delta'),
        foundItem(desc: 'alpha beta gamma delta'),
      )!;
      expect(m.value, 60 + 25);
    });
  });

  group('time and place', () {
    test('found more than 3 h before the loss is -25, exactly 3 h is fine', () {
      int at(Duration before) => matcher
          .score(lostItem(), foundItem(time: baseTime.subtract(before)))!
          .value;
      expect(at(const Duration(hours: 3)), 80);
      expect(at(const Duration(hours: 3, minutes: 1)), 80 - 10 - 25);
    });

    test('<1 km is +10, <3 km is +5, further is 0', () {
      int at(String place) =>
          matcher.score(lostItem(), foundItem(place: place))!.value;
      expect(at('KP-7'), 80); // 0.80 km from KP-1
      expect(at('KP-2'), 75); // 1.49 km
      expect(at('KP-8'), 70); // 7.66 km
    });

    test('haversine distances agree with the prototype', () {
      expect(testKendras.distanceKm('KP-1', 'KP-2'), closeTo(1.4933, 1e-4));
      expect(testKendras.distanceKm('KP-1', 'KP-9'), closeTo(20.5865, 1e-4));
      expect(testKendras.distanceKm('KP-1', 'KP-404'), 99);
    });
  });
}
