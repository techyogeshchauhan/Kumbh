// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $RecsTable extends Recs with TableInfo<$RecsTable, Rec> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecKind>($RecsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<RecSub, String> sub =
      GeneratedColumn<String>(
        'sub',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecSub>($RecsTable.$convertersub);
  @override
  late final GeneratedColumnWithTypeConverter<RecStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecStatus>($RecsTable.$converterstatus);
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<DateTime> time = GeneratedColumn<DateTime>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kendraMeta = const VerificationMeta('kendra');
  @override
  late final GeneratedColumn<String> kendra = GeneratedColumn<String>(
    'kendra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secretMeta = const VerificationMeta('secret');
  @override
  late final GeneratedColumn<String> secret = GeneratedColumn<String>(
    'secret',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemCat?, String> cat =
      GeneratedColumn<String>(
        'cat',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ItemCat?>($RecsTable.$convertercatn);
  @override
  late final GeneratedColumnWithTypeConverter<ItemColor?, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ItemColor?>($RecsTable.$convertercolorn);
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gender?>($RecsTable.$convertergendern);
  static const VerificationMeta _clothesMeta = const VerificationMeta(
    'clothes',
  );
  @override
  late final GeneratedColumn<String> clothes = GeneratedColumn<String>(
    'clothes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pnameMeta = const VerificationMeta('pname');
  @override
  late final GeneratedColumn<String> pname = GeneratedColumn<String>(
    'pname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Phone?, String> mobile =
      GeneratedColumn<String>(
        'mobile',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Phone?>($RecsTable.$convertermobilen);
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<double>?, String>
  faceEmbedding = GeneratedColumn<String>(
    'face_embedding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<double>?>($RecsTable.$converterfaceEmbeddingn);
  static const VerificationMeta _rackMeta = const VerificationMeta('rack');
  @override
  late final GeneratedColumn<String> rack = GeneratedColumn<String>(
    'rack',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Handover?, String> hand =
      GeneratedColumn<String>(
        'hand',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Handover?>($RecsTable.$converterhandn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> notified =
      GeneratedColumn<String>(
        'notified',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($RecsTable.$converternotified);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    sub,
    status,
    time,
    created,
    place,
    kendra,
    desc,
    secret,
    cat,
    color,
    age,
    gender,
    clothes,
    pname,
    token,
    name,
    mobile,
    photoPath,
    faceEmbedding,
    rack,
    matchId,
    hand,
    notified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rec> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    } else if (isInserting) {
      context.missing(_placeMeta);
    }
    if (data.containsKey('kendra')) {
      context.handle(
        _kendraMeta,
        kendra.isAcceptableOrUnknown(data['kendra']!, _kendraMeta),
      );
    } else if (isInserting) {
      context.missing(_kendraMeta);
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    } else if (isInserting) {
      context.missing(_descMeta);
    }
    if (data.containsKey('secret')) {
      context.handle(
        _secretMeta,
        secret.isAcceptableOrUnknown(data['secret']!, _secretMeta),
      );
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('clothes')) {
      context.handle(
        _clothesMeta,
        clothes.isAcceptableOrUnknown(data['clothes']!, _clothesMeta),
      );
    }
    if (data.containsKey('pname')) {
      context.handle(
        _pnameMeta,
        pname.isAcceptableOrUnknown(data['pname']!, _pnameMeta),
      );
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('rack')) {
      context.handle(
        _rackMeta,
        rack.isAcceptableOrUnknown(data['rack']!, _rackMeta),
      );
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rec map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rec(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $RecsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      sub: $RecsTable.$convertersub.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sub'],
        )!,
      ),
      status: $RecsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}time'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      )!,
      kendra: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kendra'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      )!,
      secret: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret'],
      ),
      cat: $RecsTable.$convertercatn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cat'],
        ),
      ),
      color: $RecsTable.$convertercolorn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        ),
      ),
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      ),
      gender: $RecsTable.$convertergendern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        ),
      ),
      clothes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clothes'],
      ),
      pname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pname'],
      ),
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      mobile: $RecsTable.$convertermobilen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mobile'],
        ),
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      faceEmbedding: $RecsTable.$converterfaceEmbeddingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}face_embedding'],
        ),
      ),
      rack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rack'],
      ),
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      ),
      hand: $RecsTable.$converterhandn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}hand'],
        ),
      ),
      notified: $RecsTable.$converternotified.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}notified'],
        )!,
      ),
    );
  }

  @override
  $RecsTable createAlias(String alias) {
    return $RecsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RecKind, String, String> $converterkind =
      const EnumNameConverter<RecKind>(RecKind.values);
  static JsonTypeConverter2<RecSub, String, String> $convertersub =
      const EnumNameConverter<RecSub>(RecSub.values);
  static JsonTypeConverter2<RecStatus, String, String> $converterstatus =
      const EnumNameConverter<RecStatus>(RecStatus.values);
  static JsonTypeConverter2<ItemCat, String, String> $convertercat =
      const EnumNameConverter<ItemCat>(ItemCat.values);
  static JsonTypeConverter2<ItemCat?, String?, String?> $convertercatn =
      JsonTypeConverter2.asNullable($convertercat);
  static JsonTypeConverter2<ItemColor, String, String> $convertercolor =
      const EnumNameConverter<ItemColor>(ItemColor.values);
  static JsonTypeConverter2<ItemColor?, String?, String?> $convertercolorn =
      JsonTypeConverter2.asNullable($convertercolor);
  static JsonTypeConverter2<Gender, String, String> $convertergender =
      const EnumNameConverter<Gender>(Gender.values);
  static JsonTypeConverter2<Gender?, String?, String?> $convertergendern =
      JsonTypeConverter2.asNullable($convertergender);
  static JsonTypeConverter2<Phone, String, Object?> $convertermobile = _phone;
  static JsonTypeConverter2<Phone?, String?, Object?> $convertermobilen =
      JsonTypeConverter2.asNullable($convertermobile);
  static JsonTypeConverter2<List<double>, String, Object?>
  $converterfaceEmbedding = _doubles;
  static JsonTypeConverter2<List<double>?, String?, Object?>
  $converterfaceEmbeddingn = JsonTypeConverter2.asNullable(
    $converterfaceEmbedding,
  );
  static JsonTypeConverter2<Handover, String, Object?> $converterhand =
      _handover;
  static JsonTypeConverter2<Handover?, String?, Object?> $converterhandn =
      JsonTypeConverter2.asNullable($converterhand);
  static JsonTypeConverter2<List<String>, String, Object?> $converternotified =
      _strings;
}

class RecsCompanion extends UpdateCompanion<Rec> {
  final Value<String> id;
  final Value<RecKind> kind;
  final Value<RecSub> sub;
  final Value<RecStatus> status;
  final Value<DateTime> time;
  final Value<DateTime> created;
  final Value<String> place;
  final Value<String> kendra;
  final Value<String> desc;
  final Value<String?> secret;
  final Value<ItemCat?> cat;
  final Value<ItemColor?> color;
  final Value<int?> age;
  final Value<Gender?> gender;
  final Value<String?> clothes;
  final Value<String?> pname;
  final Value<String?> token;
  final Value<String> name;
  final Value<Phone?> mobile;
  final Value<String?> photoPath;
  final Value<List<double>?> faceEmbedding;
  final Value<String?> rack;
  final Value<String?> matchId;
  final Value<Handover?> hand;
  final Value<List<String>> notified;
  final Value<int> rowid;
  const RecsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.sub = const Value.absent(),
    this.status = const Value.absent(),
    this.time = const Value.absent(),
    this.created = const Value.absent(),
    this.place = const Value.absent(),
    this.kendra = const Value.absent(),
    this.desc = const Value.absent(),
    this.secret = const Value.absent(),
    this.cat = const Value.absent(),
    this.color = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.clothes = const Value.absent(),
    this.pname = const Value.absent(),
    this.token = const Value.absent(),
    this.name = const Value.absent(),
    this.mobile = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.faceEmbedding = const Value.absent(),
    this.rack = const Value.absent(),
    this.matchId = const Value.absent(),
    this.hand = const Value.absent(),
    this.notified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecsCompanion.insert({
    required String id,
    required RecKind kind,
    required RecSub sub,
    required RecStatus status,
    required DateTime time,
    required DateTime created,
    required String place,
    required String kendra,
    required String desc,
    this.secret = const Value.absent(),
    this.cat = const Value.absent(),
    this.color = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.clothes = const Value.absent(),
    this.pname = const Value.absent(),
    this.token = const Value.absent(),
    required String name,
    this.mobile = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.faceEmbedding = const Value.absent(),
    this.rack = const Value.absent(),
    this.matchId = const Value.absent(),
    this.hand = const Value.absent(),
    required List<String> notified,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       sub = Value(sub),
       status = Value(status),
       time = Value(time),
       created = Value(created),
       place = Value(place),
       kendra = Value(kendra),
       desc = Value(desc),
       name = Value(name),
       notified = Value(notified);
  static Insertable<Rec> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? sub,
    Expression<String>? status,
    Expression<DateTime>? time,
    Expression<DateTime>? created,
    Expression<String>? place,
    Expression<String>? kendra,
    Expression<String>? desc,
    Expression<String>? secret,
    Expression<String>? cat,
    Expression<String>? color,
    Expression<int>? age,
    Expression<String>? gender,
    Expression<String>? clothes,
    Expression<String>? pname,
    Expression<String>? token,
    Expression<String>? name,
    Expression<String>? mobile,
    Expression<String>? photoPath,
    Expression<String>? faceEmbedding,
    Expression<String>? rack,
    Expression<String>? matchId,
    Expression<String>? hand,
    Expression<String>? notified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (sub != null) 'sub': sub,
      if (status != null) 'status': status,
      if (time != null) 'time': time,
      if (created != null) 'created': created,
      if (place != null) 'place': place,
      if (kendra != null) 'kendra': kendra,
      if (desc != null) 'desc': desc,
      if (secret != null) 'secret': secret,
      if (cat != null) 'cat': cat,
      if (color != null) 'color': color,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (clothes != null) 'clothes': clothes,
      if (pname != null) 'pname': pname,
      if (token != null) 'token': token,
      if (name != null) 'name': name,
      if (mobile != null) 'mobile': mobile,
      if (photoPath != null) 'photo_path': photoPath,
      if (faceEmbedding != null) 'face_embedding': faceEmbedding,
      if (rack != null) 'rack': rack,
      if (matchId != null) 'match_id': matchId,
      if (hand != null) 'hand': hand,
      if (notified != null) 'notified': notified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecsCompanion copyWith({
    Value<String>? id,
    Value<RecKind>? kind,
    Value<RecSub>? sub,
    Value<RecStatus>? status,
    Value<DateTime>? time,
    Value<DateTime>? created,
    Value<String>? place,
    Value<String>? kendra,
    Value<String>? desc,
    Value<String?>? secret,
    Value<ItemCat?>? cat,
    Value<ItemColor?>? color,
    Value<int?>? age,
    Value<Gender?>? gender,
    Value<String?>? clothes,
    Value<String?>? pname,
    Value<String?>? token,
    Value<String>? name,
    Value<Phone?>? mobile,
    Value<String?>? photoPath,
    Value<List<double>?>? faceEmbedding,
    Value<String?>? rack,
    Value<String?>? matchId,
    Value<Handover?>? hand,
    Value<List<String>>? notified,
    Value<int>? rowid,
  }) {
    return RecsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      sub: sub ?? this.sub,
      status: status ?? this.status,
      time: time ?? this.time,
      created: created ?? this.created,
      place: place ?? this.place,
      kendra: kendra ?? this.kendra,
      desc: desc ?? this.desc,
      secret: secret ?? this.secret,
      cat: cat ?? this.cat,
      color: color ?? this.color,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      clothes: clothes ?? this.clothes,
      pname: pname ?? this.pname,
      token: token ?? this.token,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      photoPath: photoPath ?? this.photoPath,
      faceEmbedding: faceEmbedding ?? this.faceEmbedding,
      rack: rack ?? this.rack,
      matchId: matchId ?? this.matchId,
      hand: hand ?? this.hand,
      notified: notified ?? this.notified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RecsTable.$converterkind.toSql(kind.value),
      );
    }
    if (sub.present) {
      map['sub'] = Variable<String>($RecsTable.$convertersub.toSql(sub.value));
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $RecsTable.$converterstatus.toSql(status.value),
      );
    }
    if (time.present) {
      map['time'] = Variable<DateTime>(time.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (kendra.present) {
      map['kendra'] = Variable<String>(kendra.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (secret.present) {
      map['secret'] = Variable<String>(secret.value);
    }
    if (cat.present) {
      map['cat'] = Variable<String>($RecsTable.$convertercatn.toSql(cat.value));
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $RecsTable.$convertercolorn.toSql(color.value),
      );
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $RecsTable.$convertergendern.toSql(gender.value),
      );
    }
    if (clothes.present) {
      map['clothes'] = Variable<String>(clothes.value);
    }
    if (pname.present) {
      map['pname'] = Variable<String>(pname.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (mobile.present) {
      map['mobile'] = Variable<String>(
        $RecsTable.$convertermobilen.toSql(mobile.value),
      );
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (faceEmbedding.present) {
      map['face_embedding'] = Variable<String>(
        $RecsTable.$converterfaceEmbeddingn.toSql(faceEmbedding.value),
      );
    }
    if (rack.present) {
      map['rack'] = Variable<String>(rack.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (hand.present) {
      map['hand'] = Variable<String>(
        $RecsTable.$converterhandn.toSql(hand.value),
      );
    }
    if (notified.present) {
      map['notified'] = Variable<String>(
        $RecsTable.$converternotified.toSql(notified.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('sub: $sub, ')
          ..write('status: $status, ')
          ..write('time: $time, ')
          ..write('created: $created, ')
          ..write('place: $place, ')
          ..write('kendra: $kendra, ')
          ..write('desc: $desc, ')
          ..write('secret: $secret, ')
          ..write('cat: $cat, ')
          ..write('color: $color, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('clothes: $clothes, ')
          ..write('pname: $pname, ')
          ..write('token: $token, ')
          ..write('name: $name, ')
          ..write('mobile: $mobile, ')
          ..write('photoPath: $photoPath, ')
          ..write('faceEmbedding: $faceEmbedding, ')
          ..write('rack: $rack, ')
          ..write('matchId: $matchId, ')
          ..write('hand: $hand, ')
          ..write('notified: $notified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$RecInsertable implements Insertable<Rec> {
  Rec _object;
  _$RecInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return RecsCompanion(
      id: Value(_object.id),
      kind: Value(_object.kind),
      sub: Value(_object.sub),
      status: Value(_object.status),
      time: Value(_object.time),
      created: Value(_object.created),
      place: Value(_object.place),
      kendra: Value(_object.kendra),
      desc: Value(_object.desc),
      secret: Value(_object.secret),
      cat: Value(_object.cat),
      color: Value(_object.color),
      age: Value(_object.age),
      gender: Value(_object.gender),
      clothes: Value(_object.clothes),
      pname: Value(_object.pname),
      token: Value(_object.token),
      name: Value(_object.name),
      mobile: Value(_object.mobile),
      photoPath: Value(_object.photoPath),
      faceEmbedding: Value(_object.faceEmbedding),
      rack: Value(_object.rack),
      matchId: Value(_object.matchId),
      hand: Value(_object.hand),
      notified: Value(_object.notified),
    ).toColumns(false);
  }
}

extension RecToInsertable on Rec {
  _$RecInsertable toInsertable() {
    return _$RecInsertable(this);
  }
}

class $BandsTable extends Bands with TableInfo<$BandsTable, Band> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BandsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childMeta = const VerificationMeta('child');
  @override
  late final GeneratedColumn<String> child = GeneratedColumn<String>(
    'child',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gender, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Gender>($BandsTable.$convertergender);
  static const VerificationMeta _parentMeta = const VerificationMeta('parent');
  @override
  late final GeneratedColumn<String> parent = GeneratedColumn<String>(
    'parent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Phone, String> mobile =
      GeneratedColumn<String>(
        'mobile',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Phone>($BandsTable.$convertermobile);
  static const VerificationMeta _gateMeta = const VerificationMeta('gate');
  @override
  late final GeneratedColumn<String> gate = GeneratedColumn<String>(
    'gate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    token,
    child,
    age,
    gender,
    parent,
    mobile,
    gate,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bands';
  @override
  VerificationContext validateIntegrity(
    Insertable<Band> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('child')) {
      context.handle(
        _childMeta,
        child.isAcceptableOrUnknown(data['child']!, _childMeta),
      );
    } else if (isInserting) {
      context.missing(_childMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('parent')) {
      context.handle(
        _parentMeta,
        parent.isAcceptableOrUnknown(data['parent']!, _parentMeta),
      );
    } else if (isInserting) {
      context.missing(_parentMeta);
    }
    if (data.containsKey('gate')) {
      context.handle(
        _gateMeta,
        gate.isAcceptableOrUnknown(data['gate']!, _gateMeta),
      );
    } else if (isInserting) {
      context.missing(_gateMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {token};
  @override
  Band map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Band(
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      child: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      gender: $BandsTable.$convertergender.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        )!,
      ),
      parent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent'],
      )!,
      mobile: $BandsTable.$convertermobile.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mobile'],
        )!,
      ),
      gate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $BandsTable createAlias(String alias) {
    return $BandsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Gender, String, String> $convertergender =
      const EnumNameConverter<Gender>(Gender.values);
  static JsonTypeConverter2<Phone, String, Object?> $convertermobile = _phone;
}

class BandsCompanion extends UpdateCompanion<Band> {
  final Value<String> token;
  final Value<String> child;
  final Value<int> age;
  final Value<Gender> gender;
  final Value<String> parent;
  final Value<Phone> mobile;
  final Value<String> gate;
  final Value<DateTime> at;
  final Value<int> rowid;
  const BandsCompanion({
    this.token = const Value.absent(),
    this.child = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.parent = const Value.absent(),
    this.mobile = const Value.absent(),
    this.gate = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BandsCompanion.insert({
    required String token,
    required String child,
    required int age,
    required Gender gender,
    required String parent,
    required Phone mobile,
    required String gate,
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : token = Value(token),
       child = Value(child),
       age = Value(age),
       gender = Value(gender),
       parent = Value(parent),
       mobile = Value(mobile),
       gate = Value(gate),
       at = Value(at);
  static Insertable<Band> custom({
    Expression<String>? token,
    Expression<String>? child,
    Expression<int>? age,
    Expression<String>? gender,
    Expression<String>? parent,
    Expression<String>? mobile,
    Expression<String>? gate,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (token != null) 'token': token,
      if (child != null) 'child': child,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (parent != null) 'parent': parent,
      if (mobile != null) 'mobile': mobile,
      if (gate != null) 'gate': gate,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BandsCompanion copyWith({
    Value<String>? token,
    Value<String>? child,
    Value<int>? age,
    Value<Gender>? gender,
    Value<String>? parent,
    Value<Phone>? mobile,
    Value<String>? gate,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return BandsCompanion(
      token: token ?? this.token,
      child: child ?? this.child,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      parent: parent ?? this.parent,
      mobile: mobile ?? this.mobile,
      gate: gate ?? this.gate,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (child.present) {
      map['child'] = Variable<String>(child.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $BandsTable.$convertergender.toSql(gender.value),
      );
    }
    if (parent.present) {
      map['parent'] = Variable<String>(parent.value);
    }
    if (mobile.present) {
      map['mobile'] = Variable<String>(
        $BandsTable.$convertermobile.toSql(mobile.value),
      );
    }
    if (gate.present) {
      map['gate'] = Variable<String>(gate.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BandsCompanion(')
          ..write('token: $token, ')
          ..write('child: $child, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('parent: $parent, ')
          ..write('mobile: $mobile, ')
          ..write('gate: $gate, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$BandInsertable implements Insertable<Band> {
  Band _object;
  _$BandInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return BandsCompanion(
      token: Value(_object.token),
      child: Value(_object.child),
      age: Value(_object.age),
      gender: Value(_object.gender),
      parent: Value(_object.parent),
      mobile: Value(_object.mobile),
      gate: Value(_object.gate),
      at: Value(_object.at),
    ).toColumns(false);
  }
}

extension BandToInsertable on Band {
  _$BandInsertable toInsertable() {
    return _$BandInsertable(this);
  }
}

class $SmsLogsTable extends SmsLogs with TableInfo<$SmsLogsTable, SmsLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Phone, String> to =
      GeneratedColumn<String>(
        'to',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Phone>($SmsLogsTable.$converterto);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportIdMeta = const VerificationMeta(
    'reportId',
  );
  @override
  late final GeneratedColumn<String> reportId = GeneratedColumn<String>(
    'report_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, to, body, at, reportId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('report_id')) {
      context.handle(
        _reportIdMeta,
        reportId.isAcceptableOrUnknown(data['report_id']!, _reportIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsLog(
      to: $SmsLogsTable.$converterto.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      reportId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_id'],
      ),
    );
  }

  @override
  $SmsLogsTable createAlias(String alias) {
    return $SmsLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Phone, String, Object?> $converterto = _phone;
}

class SmsLogsCompanion extends UpdateCompanion<SmsLog> {
  final Value<int> id;
  final Value<Phone> to;
  final Value<String> body;
  final Value<DateTime> at;
  final Value<String?> reportId;
  const SmsLogsCompanion({
    this.id = const Value.absent(),
    this.to = const Value.absent(),
    this.body = const Value.absent(),
    this.at = const Value.absent(),
    this.reportId = const Value.absent(),
  });
  SmsLogsCompanion.insert({
    this.id = const Value.absent(),
    required Phone to,
    required String body,
    required DateTime at,
    this.reportId = const Value.absent(),
  }) : to = Value(to),
       body = Value(body),
       at = Value(at);
  static Insertable<SmsLog> custom({
    Expression<int>? id,
    Expression<String>? to,
    Expression<String>? body,
    Expression<DateTime>? at,
    Expression<String>? reportId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (to != null) 'to': to,
      if (body != null) 'body': body,
      if (at != null) 'at': at,
      if (reportId != null) 'report_id': reportId,
    });
  }

  SmsLogsCompanion copyWith({
    Value<int>? id,
    Value<Phone>? to,
    Value<String>? body,
    Value<DateTime>? at,
    Value<String?>? reportId,
  }) {
    return SmsLogsCompanion(
      id: id ?? this.id,
      to: to ?? this.to,
      body: body ?? this.body,
      at: at ?? this.at,
      reportId: reportId ?? this.reportId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (to.present) {
      map['to'] = Variable<String>($SmsLogsTable.$converterto.toSql(to.value));
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reportId.present) {
      map['report_id'] = Variable<String>(reportId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsLogsCompanion(')
          ..write('id: $id, ')
          ..write('to: $to, ')
          ..write('body: $body, ')
          ..write('at: $at, ')
          ..write('reportId: $reportId')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $RecsTable recs = $RecsTable(this);
  late final $BandsTable bands = $BandsTable(this);
  late final $SmsLogsTable smsLogs = $SmsLogsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    recs,
    bands,
    smsLogs,
    settings,
  ];
}

typedef $$RecsTableCreateCompanionBuilder = RecsCompanion Function({
  required String id,
  required RecKind kind,
  required RecSub sub,
  required RecStatus status,
  required DateTime time,
  required DateTime created,
  required String place,
  required String kendra,
  required String desc,
  Value<String?> secret,
  Value<ItemCat?> cat,
  Value<ItemColor?> color,
  Value<int?> age,
  Value<Gender?> gender,
  Value<String?> clothes,
  Value<String?> pname,
  Value<String?> token,
  required String name,
  Value<Phone?> mobile,
  Value<String?> photoPath,
  Value<List<double>?> faceEmbedding,
  Value<String?> rack,
  Value<String?> matchId,
  Value<Handover?> hand,
  required List<String> notified,
  Value<int> rowid,
});
typedef $$RecsTableUpdateCompanionBuilder = RecsCompanion Function({
  Value<String> id,
  Value<RecKind> kind,
  Value<RecSub> sub,
  Value<RecStatus> status,
  Value<DateTime> time,
  Value<DateTime> created,
  Value<String> place,
  Value<String> kendra,
  Value<String> desc,
  Value<String?> secret,
  Value<ItemCat?> cat,
  Value<ItemColor?> color,
  Value<int?> age,
  Value<Gender?> gender,
  Value<String?> clothes,
  Value<String?> pname,
  Value<String?> token,
  Value<String> name,
  Value<Phone?> mobile,
  Value<String?> photoPath,
  Value<List<double>?> faceEmbedding,
  Value<String?> rack,
  Value<String?> matchId,
  Value<Handover?> hand,
  Value<List<String>> notified,
  Value<int> rowid,
});

class $$RecsTableFilterComposer extends Composer<_$AppDb, $RecsTable> {
  $$RecsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecKind, RecKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecSub, RecSub, String> get sub =>
      $composableBuilder(
        column: $table.sub,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<RecStatus, RecStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kendra => $composableBuilder(
    column: $table.kendra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secret => $composableBuilder(
    column: $table.secret,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ItemCat?, ItemCat, String> get cat =>
      $composableBuilder(
        column: $table.cat,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ItemColor?, ItemColor, String> get color =>
      $composableBuilder(
        column: $table.color,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gender?, Gender, String> get gender =>
      $composableBuilder(
        column: $table.gender,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get clothes => $composableBuilder(
    column: $table.clothes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pname => $composableBuilder(
    column: $table.pname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Phone?, Phone, String> get mobile =>
      $composableBuilder(
        column: $table.mobile,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<double>?, List<double>, String>
  get faceEmbedding => $composableBuilder(
    column: $table.faceEmbedding,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get rack => $composableBuilder(
    column: $table.rack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Handover?, Handover, String> get hand =>
      $composableBuilder(
        column: $table.hand,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get notified => $composableBuilder(
    column: $table.notified,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$RecsTableOrderingComposer extends Composer<_$AppDb, $RecsTable> {
  $$RecsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sub => $composableBuilder(
    column: $table.sub,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kendra => $composableBuilder(
    column: $table.kendra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secret => $composableBuilder(
    column: $table.secret,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cat => $composableBuilder(
    column: $table.cat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clothes => $composableBuilder(
    column: $table.clothes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pname => $composableBuilder(
    column: $table.pname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faceEmbedding => $composableBuilder(
    column: $table.faceEmbedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rack => $composableBuilder(
    column: $table.rack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hand => $composableBuilder(
    column: $table.hand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notified => $composableBuilder(
    column: $table.notified,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecsTableAnnotationComposer extends Composer<_$AppDb, $RecsTable> {
  $$RecsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecSub, String> get sub =>
      $composableBuilder(column: $table.sub, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get kendra =>
      $composableBuilder(column: $table.kendra, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<String> get secret =>
      $composableBuilder(column: $table.secret, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemCat?, String> get cat =>
      $composableBuilder(column: $table.cat, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemColor?, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender?, String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get clothes =>
      $composableBuilder(column: $table.clothes, builder: (column) => column);

  GeneratedColumn<String> get pname =>
      $composableBuilder(column: $table.pname, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Phone?, String> get mobile =>
      $composableBuilder(column: $table.mobile, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<double>?, String> get faceEmbedding =>
      $composableBuilder(
        column: $table.faceEmbedding,
        builder: (column) => column,
      );

  GeneratedColumn<String> get rack =>
      $composableBuilder(column: $table.rack, builder: (column) => column);

  GeneratedColumn<String> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Handover?, String> get hand =>
      $composableBuilder(column: $table.hand, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get notified =>
      $composableBuilder(column: $table.notified, builder: (column) => column);
}

class $$RecsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $RecsTable,
          Rec,
          $$RecsTableFilterComposer,
          $$RecsTableOrderingComposer,
          $$RecsTableAnnotationComposer,
          $$RecsTableCreateCompanionBuilder,
          $$RecsTableUpdateCompanionBuilder,
          (Rec, BaseReferences<_$AppDb, $RecsTable, Rec>),
          Rec,
          PrefetchHooks Function()
        > {
  $$RecsTableTableManager(_$AppDb db, $RecsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<RecKind> kind = const Value.absent(),
                Value<RecSub> sub = const Value.absent(),
                Value<RecStatus> status = const Value.absent(),
                Value<DateTime> time = const Value.absent(),
                Value<DateTime> created = const Value.absent(),
                Value<String> place = const Value.absent(),
                Value<String> kendra = const Value.absent(),
                Value<String> desc = const Value.absent(),
                Value<String?> secret = const Value.absent(),
                Value<ItemCat?> cat = const Value.absent(),
                Value<ItemColor?> color = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                Value<String?> clothes = const Value.absent(),
                Value<String?> pname = const Value.absent(),
                Value<String?> token = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Phone?> mobile = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<List<double>?> faceEmbedding = const Value.absent(),
                Value<String?> rack = const Value.absent(),
                Value<String?> matchId = const Value.absent(),
                Value<Handover?> hand = const Value.absent(),
                Value<List<String>> notified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecsCompanion(
                id: id,
                kind: kind,
                sub: sub,
                status: status,
                time: time,
                created: created,
                place: place,
                kendra: kendra,
                desc: desc,
                secret: secret,
                cat: cat,
                color: color,
                age: age,
                gender: gender,
                clothes: clothes,
                pname: pname,
                token: token,
                name: name,
                mobile: mobile,
                photoPath: photoPath,
                faceEmbedding: faceEmbedding,
                rack: rack,
                matchId: matchId,
                hand: hand,
                notified: notified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required RecKind kind,
                required RecSub sub,
                required RecStatus status,
                required DateTime time,
                required DateTime created,
                required String place,
                required String kendra,
                required String desc,
                Value<String?> secret = const Value.absent(),
                Value<ItemCat?> cat = const Value.absent(),
                Value<ItemColor?> color = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                Value<String?> clothes = const Value.absent(),
                Value<String?> pname = const Value.absent(),
                Value<String?> token = const Value.absent(),
                required String name,
                Value<Phone?> mobile = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<List<double>?> faceEmbedding = const Value.absent(),
                Value<String?> rack = const Value.absent(),
                Value<String?> matchId = const Value.absent(),
                Value<Handover?> hand = const Value.absent(),
                required List<String> notified,
                Value<int> rowid = const Value.absent(),
              }) => RecsCompanion.insert(
                id: id,
                kind: kind,
                sub: sub,
                status: status,
                time: time,
                created: created,
                place: place,
                kendra: kendra,
                desc: desc,
                secret: secret,
                cat: cat,
                color: color,
                age: age,
                gender: gender,
                clothes: clothes,
                pname: pname,
                token: token,
                name: name,
                mobile: mobile,
                photoPath: photoPath,
                faceEmbedding: faceEmbedding,
                rack: rack,
                matchId: matchId,
                hand: hand,
                notified: notified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecsTable, Rec>(table),
                  BaseReferences<_$AppDb, $RecsTable, Rec>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $RecsTable,
      Rec,
      $$RecsTableFilterComposer,
      $$RecsTableOrderingComposer,
      $$RecsTableAnnotationComposer,
      $$RecsTableCreateCompanionBuilder,
      $$RecsTableUpdateCompanionBuilder,
      (Rec, BaseReferences<_$AppDb, $RecsTable, Rec>),
      Rec,
      PrefetchHooks Function()
    >;
typedef $$BandsTableCreateCompanionBuilder = BandsCompanion Function({
  required String token,
  required String child,
  required int age,
  required Gender gender,
  required String parent,
  required Phone mobile,
  required String gate,
  required DateTime at,
  Value<int> rowid,
});
typedef $$BandsTableUpdateCompanionBuilder = BandsCompanion Function({
  Value<String> token,
  Value<String> child,
  Value<int> age,
  Value<Gender> gender,
  Value<String> parent,
  Value<Phone> mobile,
  Value<String> gate,
  Value<DateTime> at,
  Value<int> rowid,
});

class $$BandsTableFilterComposer extends Composer<_$AppDb, $BandsTable> {
  $$BandsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get child => $composableBuilder(
    column: $table.child,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gender, Gender, String> get gender =>
      $composableBuilder(
        column: $table.gender,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get parent => $composableBuilder(
    column: $table.parent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Phone, Phone, String> get mobile =>
      $composableBuilder(
        column: $table.mobile,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get gate => $composableBuilder(
    column: $table.gate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BandsTableOrderingComposer extends Composer<_$AppDb, $BandsTable> {
  $$BandsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get child => $composableBuilder(
    column: $table.child,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parent => $composableBuilder(
    column: $table.parent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gate => $composableBuilder(
    column: $table.gate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BandsTableAnnotationComposer extends Composer<_$AppDb, $BandsTable> {
  $$BandsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get child =>
      $composableBuilder(column: $table.child, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender, String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get parent =>
      $composableBuilder(column: $table.parent, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Phone, String> get mobile =>
      $composableBuilder(column: $table.mobile, builder: (column) => column);

  GeneratedColumn<String> get gate =>
      $composableBuilder(column: $table.gate, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$BandsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $BandsTable,
          Band,
          $$BandsTableFilterComposer,
          $$BandsTableOrderingComposer,
          $$BandsTableAnnotationComposer,
          $$BandsTableCreateCompanionBuilder,
          $$BandsTableUpdateCompanionBuilder,
          (Band, BaseReferences<_$AppDb, $BandsTable, Band>),
          Band,
          PrefetchHooks Function()
        > {
  $$BandsTableTableManager(_$AppDb db, $BandsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BandsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BandsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BandsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> token = const Value.absent(),
                Value<String> child = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<Gender> gender = const Value.absent(),
                Value<String> parent = const Value.absent(),
                Value<Phone> mobile = const Value.absent(),
                Value<String> gate = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BandsCompanion(
                token: token,
                child: child,
                age: age,
                gender: gender,
                parent: parent,
                mobile: mobile,
                gate: gate,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String token,
                required String child,
                required int age,
                required Gender gender,
                required String parent,
                required Phone mobile,
                required String gate,
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => BandsCompanion.insert(
                token: token,
                child: child,
                age: age,
                gender: gender,
                parent: parent,
                mobile: mobile,
                gate: gate,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BandsTable, Band>(table),
                  BaseReferences<_$AppDb, $BandsTable, Band>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BandsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $BandsTable,
      Band,
      $$BandsTableFilterComposer,
      $$BandsTableOrderingComposer,
      $$BandsTableAnnotationComposer,
      $$BandsTableCreateCompanionBuilder,
      $$BandsTableUpdateCompanionBuilder,
      (Band, BaseReferences<_$AppDb, $BandsTable, Band>),
      Band,
      PrefetchHooks Function()
    >;
typedef $$SmsLogsTableCreateCompanionBuilder = SmsLogsCompanion Function({
  Value<int> id,
  required Phone to,
  required String body,
  required DateTime at,
  Value<String?> reportId,
});
typedef $$SmsLogsTableUpdateCompanionBuilder = SmsLogsCompanion Function({
  Value<int> id,
  Value<Phone> to,
  Value<String> body,
  Value<DateTime> at,
  Value<String?> reportId,
});

class $$SmsLogsTableFilterComposer extends Composer<_$AppDb, $SmsLogsTable> {
  $$SmsLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Phone, Phone, String> get to =>
      $composableBuilder(
        column: $table.to,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportId => $composableBuilder(
    column: $table.reportId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmsLogsTableOrderingComposer extends Composer<_$AppDb, $SmsLogsTable> {
  $$SmsLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get to => $composableBuilder(
    column: $table.to,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportId => $composableBuilder(
    column: $table.reportId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmsLogsTableAnnotationComposer
    extends Composer<_$AppDb, $SmsLogsTable> {
  $$SmsLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Phone, String> get to =>
      $composableBuilder(column: $table.to, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reportId =>
      $composableBuilder(column: $table.reportId, builder: (column) => column);
}

class $$SmsLogsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SmsLogsTable,
          SmsLog,
          $$SmsLogsTableFilterComposer,
          $$SmsLogsTableOrderingComposer,
          $$SmsLogsTableAnnotationComposer,
          $$SmsLogsTableCreateCompanionBuilder,
          $$SmsLogsTableUpdateCompanionBuilder,
          (SmsLog, BaseReferences<_$AppDb, $SmsLogsTable, SmsLog>),
          SmsLog,
          PrefetchHooks Function()
        > {
  $$SmsLogsTableTableManager(_$AppDb db, $SmsLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Phone> to = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> reportId = const Value.absent(),
              }) => SmsLogsCompanion(
                id: id,
                to: to,
                body: body,
                at: at,
                reportId: reportId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Phone to,
                required String body,
                required DateTime at,
                Value<String?> reportId = const Value.absent(),
              }) => SmsLogsCompanion.insert(
                id: id,
                to: to,
                body: body,
                at: at,
                reportId: reportId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmsLogsTable, SmsLog>(table),
                  BaseReferences<_$AppDb, $SmsLogsTable, SmsLog>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SmsLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SmsLogsTable,
      SmsLog,
      $$SmsLogsTableFilterComposer,
      $$SmsLogsTableOrderingComposer,
      $$SmsLogsTableAnnotationComposer,
      $$SmsLogsTableCreateCompanionBuilder,
      $$SmsLogsTableUpdateCompanionBuilder,
      (SmsLog, BaseReferences<_$AppDb, $SmsLogsTable, SmsLog>),
      SmsLog,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDb db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDb, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$RecsTableTableManager get recs => $$RecsTableTableManager(_db, _db.recs);
  $$BandsTableTableManager get bands =>
      $$BandsTableTableManager(_db, _db.bands);
  $$SmsLogsTableTableManager get smsLogs =>
      $$SmsLogsTableTableManager(_db, _db.smsLogs);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
