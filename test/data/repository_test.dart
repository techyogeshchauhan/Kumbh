import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/verification.dart';

import '../helpers.dart';

void main() {
  late KendraRepository repo;
  late FakePhotoStore photos;
  final now = DateTime(2027, 3, 6, 12);

  setUp(() async {
    photos = FakePhotoStore();
    repo = await openTestRepo(photos: photos, now: () => now);
  });
  tearDown(() => repo.db.close());

  Future<List<Rec>> recs() => repo.watchRecs().first;
  Future<Rec> rec(String id) async =>
      (await recs()).singleWhere((r) => r.id == id);
  Future<List<SmsLog>> sms() => repo.watchSms().first;

  /// Everything in the database as one string.
  Future<String> dump() async {
    final out = StringBuffer();
    for (final t in ['recs', 'bands', 'sms_logs']) {
      for (final row
          in await repo.db
              .customSelect('SELECT * FROM $t', variables: <Variable>[])
              .get()) {
        out.writeln(row.data);
      }
    }
    return out.toString();
  }

  RecDraft bag({
    RecKind kind = RecKind.found,
    String desc = 'नीला बैग',
    String mobile = '',
    ItemCat cat = ItemCat.bag,
    ItemColor color = ItemColor.blue,
  }) => RecDraft(
    kind: kind,
    sub: RecSub.item,
    time: now,
    place: 'KP-1',
    desc: desc,
    cat: cat,
    color: color,
    name: 'मोहन',
    mobile: mobile,
  );

  RecDraft child(RecKind kind, {String token = '', int photo = 1}) => RecDraft(
    kind: kind,
    sub: RecSub.person,
    time: now,
    place: 'KP-5',
    desc: 'पीली टोपी',
    age: 4,
    gender: Gender.f,
    clothes: 'गुलाबी फ़्रॉक',
    pname: 'मुन्नी',
    token: token,
    name: 'राधा',
    mobile: '9811122233',
    photo: onePixel(photo),
  );

  /// Walks the checklist the way staff do.
  Future<Verification> verify(String lostId) async {
    final otp = await repo.sendOtp(lostId);
    return const Verification()
        .withOtp(otp)
        .copyWith(
          otpInput: otp,
          secretOk: true,
          ident: IdentMethod.child,
          idType: IdType.aadhaar,
          idLast4: '4417',
          officer: 'SI नेगी, बैज 2231',
          supervisor: 'CO रावत',
        );
  }

  group('seed', () {
    test('all prototype records and bands survive the database', () async {
      final all = await recs();
      expect(all, hasLength(16));
      expect(await repo.watchBands().first, hasLength(2));
      expect(await sms(), isEmpty);
      final priya = await rec('KP2-F-0002');
      expect(priya.hand!.to, 'कमला देवी');
      expect(priya.hand!.idLast4, '4417');
      expect(repo.matcher.candidates(all).first.score.value, 99);
    });

    test('no full phone number is stored anywhere', () async {
      await repo.register(
        bag(kind: RecKind.lost, mobile: '9811122233'),
        kendra: 'KP-1',
      );
      final text = await dump();
      expect(text, contains('98xxxxxx21'));
      expect(text, contains('98xxxxxx33'));
      for (final n in ['9876500021', '9412200457', '9811122233']) {
        expect(text, isNot(contains(n)));
      }
    });
  });

  group('register', () {
    test('found item gets id, rack and no SMS when nothing matches', () async {
      final (r, told) = await repo.register(
        bag(cat: ItemCat.clothes),
        kendra: 'KP-1',
      );
      expect(r.id, 'KP1-F-0004');
      // KP-1 already has four records.
      expect(r.rack, 'R-5');
      expect(told, 0);
      expect(await sms(), isEmpty);
    });

    test('valuables go to the safe', () async {
      final (r, _) = await repo.register(
        bag(cat: ItemCat.jewel),
        kendra: 'KP-1',
      );
      expect(r.rack, 'तिजोरी');
    });

    test('a matching found item informs the reporter once', () async {
      final (f, told) = await repo.register(
        bag(desc: 'लाल अटैची VIP', color: ItemColor.red),
        kendra: 'KP-3',
      );
      expect(told, 1);
      expect((await rec('KP2-L-0001')).notified, [f.id]);
      final log = await sms();
      expect(log.single.to.masked, '98xxxxxx21');
      expect(log.single.body, contains('KP2-L-0001'));
      expect(log.single.body, contains('रोडवेज़ बस अड्डा (KP-3)'));
    });

    test('a lost report gets its number and the match by SMS', () async {
      final (l, told) = await repo.register(
        bag(
          kind: RecKind.lost,
          desc: 'VIP अटैची',
          color: ItemColor.red,
          mobile: '9811122233',
        ),
        kendra: webKendra,
      );
      expect(l.id, 'WEB-L-0001');
      expect(l.rack, isNull);
      expect(told, 1);
      expect(await sms(), hasLength(2));
      expect((await rec(l.id)).notified, ['KP1-F-0001']);
    });

    test('a lost report without a valid mobile is refused', () async {
      for (final m in ['', '12345']) {
        await expectLater(
          repo.register(
            bag(kind: RecKind.lost, mobile: m),
            kendra: 'KP-1',
          ),
          throwsFormatException,
        );
      }
      expect(await recs(), hasLength(16));
    });

    test('a registered band informs the parents', () async {
      await repo.register(
        child(RecKind.found, token: '7q4xk9'),
        kendra: 'KP-5',
      );
      final log = await sms();
      expect(log.single.body, contains('आरव'));
      expect(log.single.reportId, isNull);
    });

    test('ID numbers typed into free text are masked', () async {
      final (r, _) = await repo.register(
        bag(desc: 'आधार कार्ड 1234 5678 9012', cat: ItemCat.docs),
        kendra: 'KP-1',
      );
      expect(r.desc, 'आधार कार्ड xxxxxxxx9012');
      expect(await dump(), isNot(contains('1234 5678')));
    });
  });

  group('handover', () {
    test('closes both records and sends the receipt', () async {
      final v = await verify('KP2-L-0001');
      final f = await repo.handOver(
        lostId: 'KP2-L-0001',
        foundId: 'KP1-F-0001',
        verification: v,
      );
      expect(f.status, RecStatus.returned);
      final found = await rec('KP1-F-0001');
      final lost = await rec('KP2-L-0001');
      expect(found.status, RecStatus.returned);
      expect(found.matchId, lost.id);
      expect(found.hand!.to, 'सुनीता देवी');
      expect(found.hand!.idLast4, '4417');
      expect(found.hand!.supervisor, isNull);
      expect(lost.status, RecStatus.closed);
      expect(lost.matchId, found.id);
      expect((await sms()).first.body, contains('रसीद KP1-F-0001'));
    });

    test('is refused when any step is missing, and changes nothing', () async {
      final v = await verify('KP2-L-0001');
      for (final bad in [
        const Verification(),
        v.copyWith(otpInput: '0000'),
        v.copyWith(secretOk: false),
        v.copyWith(idLast4: '123456789012'),
        v.copyWith(officer: ''),
      ]) {
        await expectLater(
          repo.handOver(
            lostId: 'KP2-L-0001',
            foundId: 'KP1-F-0001',
            verification: bad,
            photo: onePixel(),
          ),
          throwsA(isA<NotAllowed>()),
        );
      }
      expect((await rec('KP1-F-0001')).status, RecStatus.stored);
      expect((await rec('KP2-L-0001')).status, RecStatus.open);
      expect(photos.files, isEmpty);
    });

    test('a bag report can never release a child', () async {
      await expectLater(
        repo.handOver(
          lostId: 'KP2-L-0001',
          foundId: 'KP1-F-0003',
          verification: await verify('KP2-L-0001'),
        ),
        throwsA(isA<NotAllowed>()),
      );
    });

    test('the same item cannot be handed over twice', () async {
      final v = await verify('KP2-L-0001');
      Future<Rec> go() => repo.handOver(
        lostId: 'KP2-L-0001',
        foundId: 'KP1-F-0001',
        verification: v,
      );
      await go();
      await expectLater(go(), throwsA(isA<NotAllowed>()));
    });

    test('person: photos of both records are deleted at closure', () async {
      final (f, _) = await repo.register(
        child(RecKind.found, photo: 1),
        kendra: 'KP-5',
      );
      final (l, _) = await repo.register(
        child(RecKind.lost, photo: 2),
        kendra: 'KP-5',
      );
      await repo.db.customStatement(
        "UPDATE recs SET face_embedding = '[0.1,0.2]' WHERE id IN (?, ?)",
        [f.id, l.id],
      );
      expect(photos.files, hasLength(2));
      expect((await rec(f.id)).faceEmbedding, [0.1, 0.2]);

      await repo.handOver(
        lostId: l.id,
        foundId: f.id,
        verification: await verify(l.id),
      );
      expect(photos.files, isEmpty);
      for (final id in [f.id, l.id]) {
        expect((await rec(id)).photoPath, isNull);
        expect((await rec(id)).faceEmbedding, isNull);
      }
    });

    test('item: the photo stays in the register', () async {
      final d = RecDraft(
        kind: RecKind.found,
        sub: RecSub.item,
        time: now,
        place: 'KP-1',
        desc: 'लाल अटैची',
        cat: ItemCat.bag,
        photo: onePixel(),
      );
      final (f, _) = await repo.register(d, kendra: 'KP-1');
      await repo.handOver(
        lostId: 'KP2-L-0001',
        foundId: f.id,
        verification: await verify('KP2-L-0001'),
      );
      expect((await rec(f.id)).photoPath, isNotNull);
    });
  });

  test('only items older than 7 days can go to the thana', () async {
    await repo.sendToThana('KP3-F-0001');
    expect((await rec('KP3-F-0001')).status, RecStatus.thana);
    for (final id in ['KP1-F-0001', 'KP1-F-0003', 'KP2-L-0001']) {
      await expectLater(repo.sendToThana(id), throwsA(isA<NotAllowed>()));
    }
  });

  test('issuing a band sends the token to the parent', () async {
    final b = await repo.issueBand(
      const BandDraft(
        parent: 'मीना',
        mobile: '9811122233',
        child: 'गोलू',
        age: 5,
        gender: Gender.m,
        gate: 'गेट 1',
      ),
    );
    expect((await repo.watchBands().first).first.token, b.token);
    expect((await sms()).single.body, contains(b.token));
  });

  test('demo reset brings back the sample data and removes photos', () async {
    await repo.register(child(RecKind.found), kendra: 'KP-5');
    await repo.sendToThana('KP3-F-0001');
    await repo.reset();
    expect(await recs(), hasLength(16));
    expect((await rec('KP3-F-0001')).status, RecStatus.stored);
    expect(await sms(), isEmpty);
    expect(photos.files, isEmpty);
    // The phone key is kept, so numbers are still recognised.
    expect((await rec('KP2-L-0001')).mobile, repo.phone('9876500021'));
  });

  test('texts read like the prototype', () async {
    final l = repo.labels;
    expect(
      l.announcement(await rec('KP1-F-0003')),
      'ध्यान दें। लगभग 6 वर्ष का एक बालक, लाल स्वेटर, नीली पैंट पहने, '
      'खोया-पाया केंद्र हर की पौड़ी (KP-1) पर सुरक्षित है। '
      'इनके परिजन कृपया तुरंत इस केंद्र पर पहुँचें।',
    );
    expect(
      l.announcement(await rec('KP6-L-0001')),
      'ध्यान दें। अंकित (घर में छोटू) नाम का लगभग 6 वर्ष का बालक, '
      'लाल स्वेटर, नीली पैंट पहने, हर की पौड़ी (KP-1) के पास अपने परिवार से '
      'बिछड़ गया है। जो भी देखे, कृपया नज़दीकी खोया-पाया केंद्र पर पहुँचाएँ।',
    );
    expect(l.title(await rec('KP1-F-0001')), 'बैग / अटैची · लाल');
    expect(l.title(await rec('KP4-F-0002')), 'बुज़ुर्ग महिला, लगभग 72 वर्ष');
    expect(l.time(DateTime(2027, 3, 6, 13, 5)), '6 मार्च, 1:05 pm');
  });
}
