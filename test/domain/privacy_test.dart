import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/phone.dart';
import 'package:khoya_paya/domain/public_view.dart';
import 'package:khoya_paya/domain/redact.dart';

import '../helpers.dart';

void main() {
  group('phone', () {
    test('is masked like 98xxxxxx21 and never keeps the full number', () {
      final p = Phone.parse('9876500021', testPhoneKey);
      expect(p.masked, '98xxxxxx21');
      expect(p.toJson().toString(), isNot(contains('765000')));
    });

    test('the same number can still be recognised', () {
      final p = Phone.parse('9876500021', testPhoneKey);
      expect(p, Phone.parse(' 98765 00021 ', testPhoneKey));
      expect(p, Phone.parse('९८७६५०००२१', testPhoneKey));
      // Same mask, different person.
      expect(p, isNot(Phone.parse('9811111121', testPhoneKey)));
    });

    test('only 10 digits are valid', () {
      expect(isValidMobile('9876500021'), isTrue);
      expect(isValidMobile('98765'), isFalse);
      expect(isValidMobile('+919876500021'), isFalse);
      expect(() => Phone.parse('98765', testPhoneKey), throwsFormatException);
    });
  });

  group('redactNumbers hides ID and phone numbers typed in free text', () {
    final cases = {
      'आधार 1234 5678 9012 है': 'आधार xxxxxxxx9012 है',
      'आधार १२३४५६७८९०१२': 'आधार xxxxxxxx9012',
      'फ़ोन 9876500021 पर बताएँ': 'फ़ोन xxxxxx0021 पर बताएँ',
      '+91-98765-00021': '+xxxxxxxx0021',
      'वोटर ABC1234567': 'वोटर xxxxxx4567',
      'PAN ABCDE1234F': 'PAN xxxxxx234F',
      'DL UK07 20110012345': 'DL xxxxxxxxxxx2345',
    };
    cases.forEach((input, want) {
      test(input, () => expect(redactNumbers(input), want));
    });

    test('ordinary text is left alone', () {
      for (final s in [
        '₹2,340 नकद, बस का टिकट',
        'SI नेगी, बैज 2231',
        'चाबी का गुच्छा, 3 चाबियाँ',
        'ट्रेन 12055, 06-03-2027',
        'लाल ट्रॉली अटैची, VIP कंपनी',
      ]) {
        expect(redactNumbers(s), s);
      }
    });
  });

  group('public view', () {
    test('of an item has the public description and nothing private', () {
      final v = PublicFound.of(
        foundItem(desc: 'लाल अटैची', photoPath: 'p.jpg'),
      )!;
      expect(v.desc, 'लाल अटैची');
      expect(v.photoPath, 'p.jpg');
    });

    test('photos of documents and valuables stay private', () {
      for (final c in [
        ItemCat.docs,
        ItemCat.jewel,
        ItemCat.purse,
        ItemCat.mobile,
      ]) {
        final v = PublicFound.of(foundItem(cat: c, photoPath: 'p.jpg'))!;
        expect(v.photoPath, isNull, reason: c.name);
      }
    });

    test('of a person has no photo and no free text', () {
      final v = PublicFound.of(foundPerson(photoPath: 'p.jpg'))!;
      expect(v.photoPath, isNull);
      expect(v.desc, '');
      expect(v.clothes, 'लाल स्वेटर');
      expect(v.age, 6);
    });

    test('lost reports and closed records are not public', () {
      expect(PublicFound.of(lostItem()), isNull);
      expect(
        PublicFound.of(foundItem().copyWith(status: RecStatus.returned)),
        isNull,
      );
    });
  });

  test('closing a person case wipes photo and face data', () {
    final r = foundPerson(photoPath: 'p.jpg')
        .copyWith(status: RecStatus.returned, wipeMedia: true);
    expect(r.photoPath, isNull);
    expect(r.faceEmbedding, isNull);
  });

  test('person groups', () {
    expect(personGroup(6, Gender.m), PersonGroup.boy);
    expect(personGroup(14, Gender.f), PersonGroup.girl);
    expect(personGroup(15, Gender.f), PersonGroup.woman);
    expect(personGroup(60, Gender.m), PersonGroup.oldMan);
    expect(personGroup(72, Gender.f), PersonGroup.oldWoman);
    expect(personGroup(null, Gender.m), PersonGroup.man);
  });
}
