import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khoya_paya/app/language.dart';
import 'package:khoya_paya/data/db.dart';
import 'package:khoya_paya/data/photo_store.dart';
import 'package:khoya_paya/data/repository.dart';
import 'package:khoya_paya/domain/kendras.dart';
import 'package:khoya_paya/domain/models.dart';
import 'package:khoya_paya/domain/phone.dart';

final testPhoneKey = List<int>.generate(32, (i) => i);

final testConfig = AppConfig.fromJson(
  jsonDecode(File('assets/config/app_config.json').readAsStringSync())
      as Map<String, dynamic>,
);
final testKendras = testConfig.kendras;

final baseTime = DateTime(2027, 3, 6, 12);
final testPhone = Phone.parse('9876500021', testPhoneKey);

Rec lostItem({
  ItemCat cat = ItemCat.bag,
  ItemColor? color = ItemColor.red,
  String desc = '',
}) => Rec(
  id: 'KP1-L-0001',
  kind: RecKind.lost,
  sub: RecSub.item,
  status: RecStatus.open,
  time: baseTime,
  created: baseTime,
  place: 'KP-1',
  kendra: 'KP-1',
  desc: desc,
  cat: cat,
  color: color,
  name: 'दावेदार',
  mobile: testPhone,
);

Rec foundItem({
  ItemCat cat = ItemCat.bag,
  ItemColor? color = ItemColor.red,
  String desc = '',
  DateTime? time,
  String place = 'KP-1',
  String? photoPath,
}) => Rec(
  id: 'KP1-F-0001',
  kind: RecKind.found,
  sub: RecSub.item,
  status: RecStatus.stored,
  time: time ?? baseTime,
  created: baseTime,
  place: place,
  kendra: 'KP-1',
  desc: desc,
  secret: 'नीली डायरी',
  cat: cat,
  color: color,
  name: 'जमाकर्ता',
  mobile: testPhone,
  rack: 'R-2',
  photoPath: photoPath,
);

Rec lostPerson({int? age = 6, Gender gender = Gender.m, String? token}) => Rec(
  id: 'KP1-L-0002',
  kind: RecKind.lost,
  sub: RecSub.person,
  status: RecStatus.open,
  time: baseTime,
  created: baseTime,
  place: 'KP-1',
  kendra: 'KP-1',
  desc: '',
  age: age,
  gender: gender,
  token: token,
  name: 'अभिभावक',
  mobile: testPhone,
);

Rec foundPerson({
  int? age = 6,
  Gender gender = Gender.m,
  String? token,
  String? photoPath,
}) => Rec(
  id: 'KP1-F-0002',
  kind: RecKind.found,
  sub: RecSub.person,
  status: RecStatus.stored,
  time: baseTime,
  created: baseTime,
  place: 'KP-1',
  kendra: 'KP-1',
  desc: '',
  age: age,
  gender: gender,
  token: token,
  pname: 'छोटू',
  clothes: 'लाल स्वेटर',
  name: 'वॉलंटियर',
  mobile: testPhone,
  photoPath: photoPath,
);

/// Remembers what was deleted, so tests can check the privacy rule.
class FakePhotoStore extends InlinePhotoStore {
  final files = <String>{};

  @override
  Future<String> save(Uint8List jpeg) async {
    final path = await super.save(jpeg);
    files.add(path);
    return path;
  }

  @override
  Future<void> delete(String path) async => files.remove(path);

  @override
  Future<void> deleteAll() async => files.clear();
}

/// A register with sample data, in memory.
Future<KendraRepository> openTestRepo({
  PhotoStore? photos,
  DateTime Function()? now,
}) async {
  for (final language in Language.values) {
    await initializeDateFormatting(language.name);
  }
  final repo = KendraRepository(
    db: AppDb(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
    photos: photos ?? FakePhotoStore(),
    config: testConfig,
    now: now ?? DateTime.now,
  );
  await repo.init();
  return repo;
}

/// Smallest valid PNG: one transparent pixel. [tail] makes it unique.
Uint8List onePixel([int tail = 0]) => Uint8List.fromList([
  ...base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
  ),
  tail,
]);
