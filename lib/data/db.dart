import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/models.dart';
import '../domain/phone.dart';

part 'db.g.dart';

final _phone = TypeConverter.json2<Phone>(
  fromJson: (j) => Phone.fromJson(j! as Map<String, dynamic>),
  toJson: (p) => p.toJson(),
);
final _handover = TypeConverter.json2<Handover>(
  fromJson: (j) => Handover.fromJson(j! as Map<String, dynamic>),
  toJson: (h) => h.toJson(),
);
final _strings = TypeConverter.json2<List<String>>(
  fromJson: (j) => (j! as List).cast<String>(),
  toJson: (l) => l,
);
final _doubles = TypeConverter.json2<List<double>>(
  fromJson: (j) => [for (final n in j! as List) (n as num).toDouble()],
  toJson: (l) => l,
);

@UseRowClass(Rec, generateInsertable: true)
class Recs extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<RecKind>()();
  TextColumn get sub => textEnum<RecSub>()();
  TextColumn get status => textEnum<RecStatus>()();
  DateTimeColumn get time => dateTime()();
  DateTimeColumn get created => dateTime()();
  TextColumn get place => text()();
  TextColumn get kendra => text()();
  TextColumn get desc => text()();
  TextColumn get secret => text().nullable()();
  TextColumn get cat => textEnum<ItemCat>().nullable()();
  TextColumn get color => textEnum<ItemColor>().nullable()();
  IntColumn get age => integer().nullable()();
  TextColumn get gender => textEnum<Gender>().nullable()();
  TextColumn get clothes => text().nullable()();
  TextColumn get pname => text().nullable()();
  TextColumn get token => text().nullable()();
  TextColumn get name => text()();
  TextColumn get mobile => text().map(_phone).nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get faceEmbedding => text().map(_doubles).nullable()();
  TextColumn get rack => text().nullable()();
  TextColumn get matchId => text().nullable()();
  TextColumn get hand => text().map(_handover).nullable()();
  TextColumn get notified => text().map(_strings)();

  @override
  Set<Column> get primaryKey => {id};
}

@UseRowClass(Band, generateInsertable: true)
class Bands extends Table {
  TextColumn get token => text()();
  TextColumn get child => text()();
  IntColumn get age => integer()();
  TextColumn get gender => textEnum<Gender>()();
  TextColumn get parent => text()();
  TextColumn get mobile => text().map(_phone)();
  TextColumn get gate => text()();
  DateTimeColumn get at => dateTime()();

  @override
  Set<Column> get primaryKey => {token};
}

@UseRowClass(SmsLog)
class SmsLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get to => text().map(_phone)();
  TextColumn get body => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get reportId => text().nullable()();
}

/// Small values that must survive a restart: role, kendra, phone key.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Recs, Bands, SmsLogs, Settings])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'khoya_paya',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  Future<String?> setting(String key) async => (await (select(
    settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> putSetting(String key, String value) => into(settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
