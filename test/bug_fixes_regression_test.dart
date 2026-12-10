import 'package:flutter_test/flutter_test.dart';
import 'package:khoya_paya/app/labels.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/domain/kendras.dart';
import 'package:khoya_paya/domain/matching.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/verification.dart';

import 'helpers.dart';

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

  RecDraft child(RecKind kind) => RecDraft(
    kind: kind,
    sub: RecSub.person,
    time: now,
    place: 'KP-5',
    desc: 'पीली टोपी',
    age: 4,
    gender: Gender.f,
    clothes: 'गुलाबी फ़्रॉक',
    pname: 'मुन्नी',
    name: 'राधा',
    mobile: '9811122233',
    photo: onePixel(kind == RecKind.lost ? 1 : 2),
  );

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

  test(
    'B-8: person handover with closure photo deletes all three photos and clears hand.photoPath',
    () async {
      final (lost, _) = await repo.register(child(RecKind.lost), kendra: 'KP-5');
      final (found, _) =
          await repo.register(child(RecKind.found), kendra: 'KP-5');
      expect(photos.files, hasLength(2));

      final v = await verify(lost.id);
      final closedFound = await repo.handOver(
        lostId: lost.id,
        foundId: found.id,
        verification: v,
        photo: onePixel(3),
      );

      expect(closedFound.status, RecStatus.returned);
      expect(closedFound.photoPath, isNull);
      expect(closedFound.hand, isNotNull);
      expect(closedFound.hand!.photoPath, isNull);

      final closedLost = await rec(lost.id);
      expect(closedLost.status, RecStatus.closed);
      expect(closedLost.photoPath, isNull);
      expect(photos.files, isEmpty);
    },
  );

  test(
    'B-2: applyDirectoryJson updates repo.kendras and matcher reactively',
    () async {
      final initialCount = repo.kendras.all.length;
      final emitted = <KendraDirectory>[];
      final sub = repo.watchKendras().listen(emitted.add);
      await Future<void>.delayed(Duration.zero);

      repo.applyDirectoryJson(<String, dynamic>{
        'kendras': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'KP-99',
            'name': 'लाइव सिंक शिविर',
            'nameEn': 'Live Sync Camp',
            'lat': 29.951,
            'lng': 78.172,
          },
        ],
      });
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      final updated = await repo.watchKendras().first;
      expect(emitted.length, greaterThanOrEqualTo(2));
      expect(updated.all.any((k) => k.id == 'KP-99'), isTrue);
      expect(repo.kendras.all.any((k) => k.id == 'KP-99'), isTrue);

      final kp99 = repo.kendras.all.singleWhere((k) => k.id == 'KP-99');
      expect(kp99.name, 'लाइव सिंक शिविर');
      expect(kp99.nameEn, 'Live Sync Camp');

      final (lost, _) = await repo.register(
        RecDraft(
          kind: RecKind.lost,
          sub: RecSub.item,
          time: now,
          place: 'KP-99',
          desc: 'नीला बैग',
          cat: ItemCat.bag,
          color: ItemColor.blue,
          name: 'मोहन',
          mobile: '9811122233',
        ),
        kendra: 'KP-99',
      );
      final (found, _) = await repo.register(
        RecDraft(
          kind: RecKind.found,
          sub: RecSub.item,
          time: now,
          place: 'KP-99',
          desc: 'नीला बैग',
          cat: ItemCat.bag,
          color: ItemColor.blue,
          name: 'सोहन',
          mobile: '',
        ),
        kendra: 'KP-99',
      );
      final match = repo.matcher.score(lost, found);
      expect(match, isNotNull);
      expect(match!.reasons, contains(MatchReason.place));

      // Empty/invalid directory payload must not wipe existing kendras.
      repo.applyDirectoryJson(<String, dynamic>{'kendras': <dynamic>[]});
      expect(repo.kendras.all.length, greaterThanOrEqualTo(1));
      expect(initialCount, greaterThan(0));
    },
  );

  test(
    'Round-2 #3: PA announcement omits question marks when age is unknown',
    () async {
      final (foundNoAge, _) = await repo.register(
        RecDraft(
          kind: RecKind.found,
          sub: RecSub.person,
          time: now,
          place: 'KP-1',
          desc: 'नीली शर्ट',
          gender: Gender.m,
          name: '',
          mobile: '',
        ),
        kendra: 'KP-1',
      );
      final (lostNoAge, _) = await repo.register(
        RecDraft(
          kind: RecKind.lost,
          sub: RecSub.person,
          time: now,
          place: 'KP-2',
          desc: 'खोया हुआ व्यक्ति',
          pname: 'रमेश',
          gender: Gender.m,
          name: 'सुरेश',
          mobile: '9811122233',
        ),
        kendra: 'KP-2',
      );

      for (final lang in [Language.hi, Language.en]) {
        final labels = Labels(lang, repo.kendras);
        final paFound = labels.announcement(foundNoAge);
        final paLost = labels.announcement(lostNoAge);
        expect(paFound, isNot(contains('?')));
        expect(paLost, isNot(contains('?')));
        expect(paFound, isNotEmpty);
        expect(paLost, isNotEmpty);
      }
    },
  );
}
