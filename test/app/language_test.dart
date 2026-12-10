import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/app/labels.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/data/seed.dart';
import 'package:khoya_paya/domain/matching.dart';
import 'package:khoya_paya/domain/models.dart';

import '../helpers.dart';

final _devanagari = RegExp('[\u0900-\u097f]');

void main() {
  test('both languages have the same strings', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;
    Set<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@')).toSet();
    final hi = arb('hi');
    final en = arb('en');
    expect(keys(en), keys(hi));
    for (final k in keys(en)) {
      expect(en[k], isNot(matches(_devanagari)), reason: k);
    }
  });

  group('English sample data', () {
    final seed = buildSeed(baseTime, testPhoneKey, Language.en);

    test('is in English', () {
      for (final r in seed.recs) {
        for (final text in [r.desc, r.secret, r.clothes, r.pname, r.name]) {
          expect(text ?? '', isNot(matches(_devanagari)), reason: r.id);
        }
      }
    });

    test('matches exactly like the Hindi one', () {
      List<(String, String, int)> scores(Language language) => [
        for (final p in MatchEngine(
          testKendras,
        ).candidates(buildSeed(baseTime, testPhoneKey, language).recs))
          (p.lost.id, p.found.id, p.score.value),
      ];
      expect(scores(Language.en), scores(Language.hi));
    });
  });

  group('labels', () {
    final en = Labels(Language.en, testKendras);

    test('kendras, rack and time follow the language', () {
      expect(en.kendra('KP-1'), 'Har Ki Pauri (KP-1)');
      expect(
        Labels(Language.hi, testKendras).kendra('KP-1'),
        'हर की पौड़ी (KP-1)',
      );
      expect(en.rack('तिजोरी'), 'Safe');
      expect(en.rack('R-2'), 'R-2');
    });

    test('announcements are proper English', () {
      final recs = buildSeed(baseTime, testPhoneKey, Language.en).recs;
      String say(String id) =>
          en.announcement(recs.singleWhere((r) => r.id == id));
      expect(
        say('KP4-F-0002'),
        'Attention please. An older woman, about 72 years old, wearing green '
        'sari, white shawl, is safe at Mansa Devi Marg (KP-4). Her family is '
        'asked to come to the centre.',
      );
      expect(
        say('KP6-L-0001'),
        'Attention please. A boy named Ankit (Chhotu at home), about 6 years '
        'old, wearing red sweater, blue trousers, has been separated from '
        'family near Har Ki Pauri (KP-1). If you see him, please bring him to '
        'the nearest lost and found centre.',
      );
    });
  });

  group('switching', () {
    late KendraRepository repo;
    setUp(() async => repo = await openTestRepo());
    tearDown(() => repo.db.close());

    Future<Rec> rec(String id) async =>
        (await repo.watchRecs().first).singleWhere((r) => r.id == id);

    test('untouched sample data follows the language, both ways', () async {
      await repo.setLanguage(Language.en);
      expect((await rec('KP2-L-0001')).name, 'Sunita Devi');
      expect((await repo.watchBands().first).first.child, 'Aarav');
      await repo.setLanguage(Language.hi);
      expect((await rec('KP2-L-0001')).name, 'सुनीता देवी');
    });

    test('never replaces data someone has worked with', () async {
      final actions = <String, Future<void> Function()>{
        'found item without any SMS': () => repo.register(
          RecDraft(
            kind: RecKind.found,
            sub: RecSub.item,
            time: DateTime.now(),
            place: 'KP-1',
            desc: 'छाता',
            cat: ItemCat.other,
          ),
          kendra: 'KP-1',
        ),
        'sent to thana': () => repo.sendToThana('KP3-F-0001'),
        'OTP sent': () => repo.sendOtp('KP2-L-0001'),
      };
      for (final MapEntry(key: what, value: act) in actions.entries) {
        await repo.setLanguage(Language.hi);
        await repo.reset();
        await act();
        await repo.setLanguage(Language.en);
        expect((await rec('KP2-L-0001')).name, 'सुनीता देवी', reason: what);
      }
    });

    test('new SMS use the chosen language', () async {
      await repo.setLanguage(Language.en);
      await repo.sendOtp('KP2-L-0001');
      expect(
        (await repo.watchSms().first).single.body,
        contains('Your handover OTP'),
      );
    });

    test('the choice is remembered', () async {
      await repo.setLanguage(Language.en);
      final again = KendraRepository(
        db: repo.db,
        photos: repo.photos,
        config: testConfig,
      );
      await again.init();
      expect(again.language, Language.en);
    });
  });
}
