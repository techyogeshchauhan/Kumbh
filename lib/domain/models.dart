import 'phone.dart';

enum RecKind { found, lost }

enum RecSub { item, person }

/// Found records use stored / returned / thana, lost reports use open / closed.
enum RecStatus { stored, returned, thana, open, closed }

enum ItemCat {
  bag,
  purse,
  mobile,
  docs,
  jewel,
  keys,
  clothes,
  other;

  /// Kept in the safe, and a senior officer must approve the handover.
  bool get isValuable => this == purse || this == mobile || this == jewel;
}

enum ItemColor {
  red,
  blue,
  green,
  black,
  white,
  yellow,
  brown,
  grey,
  pink,
  orange,
  multi,
}

enum Gender { m, f }

enum IdType { aadhaar, voter, driving, ration, other }

/// [Rec.kendra] of reports that pilgrims file themselves.
const webKendra = 'WEB';

enum PersonGroup { boy, girl, man, woman, oldMan, oldWoman }

PersonGroup personGroup(int? age, Gender? gender) {
  final female = gender == Gender.f;
  final a = age ?? 0;
  if (a > 0 && a < 15) return female ? PersonGroup.girl : PersonGroup.boy;
  if (a >= 60) return female ? PersonGroup.oldWoman : PersonGroup.oldMan;
  return female ? PersonGroup.woman : PersonGroup.man;
}

class Handover {
  const Handover({
    required this.to,
    required this.at,
    this.mobile,
    this.idType,
    this.idLast4 = '',
    this.officer = '',
    this.supervisor,
    this.photoPath,
  });

  factory Handover.fromJson(Map<String, dynamic> j) => Handover(
    to: j['to'] as String,
    at: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
    mobile: j['mobile'] == null
        ? null
        : Phone.fromJson(j['mobile'] as Map<String, dynamic>),
    idType: j['idType'] == null
        ? null
        : IdType.values.byName(j['idType'] as String),
    idLast4: j['idLast4'] as String? ?? '',
    officer: j['officer'] as String? ?? '',
    supervisor: j['supervisor'] as String?,
    photoPath: j['photoPath'] as String?,
  );

  final String to;
  final DateTime at;
  final Phone? mobile;

  /// Null when an unclaimed item goes to the police malkhana.
  final IdType? idType;

  /// Only the last four digits are ever recorded.
  final String idLast4;
  final String officer;
  final String? supervisor;
  final String? photoPath;

  Map<String, dynamic> toJson() => {
    'to': to,
    'at': at.millisecondsSinceEpoch,
    'mobile': mobile?.toJson(),
    'idType': idType?.name,
    'idLast4': idLast4,
    'officer': officer,
    'supervisor': supervisor,
    'photoPath': photoPath,
  };
}

/// One line of the register: something found, or a report of something lost.
class Rec {
  const Rec({
    required this.id,
    required this.kind,
    required this.sub,
    required this.status,
    required this.time,
    required this.created,
    required this.place,
    required this.kendra,
    required this.desc,
    this.secret,
    this.cat,
    this.color,
    this.age,
    this.gender,
    this.clothes,
    this.pname,
    this.token,
    this.name = '',
    this.mobile,
    this.photoPath,
    this.faceEmbedding,
    this.rack,
    this.matchId,
    this.hand,
    this.notified = const [],
  });

  /// `KP1-F-0001`, `KP2-L-0001` or `WEB-L-0001`.
  final String id;
  final RecKind kind;
  final RecSub sub;
  final RecStatus status;

  /// When it was found or lost, as told to the staff.
  final DateTime time;
  final DateTime created;

  /// Kendra zone where it was found or last seen.
  final String place;

  /// Kendra that registered it, or [webKendra].
  final String kendra;

  /// Public description.
  final String desc;

  /// Found items only, staff only: used to quiz the claimant.
  final String? secret;
  final ItemCat? cat;
  final ItemColor? color;

  final int? age;
  final Gender? gender;
  final String? clothes;
  final String? pname;
  final String? token;

  /// Finder (found) or reporter (lost).
  final String name;
  final Phone? mobile;
  final String? photoPath;
  final List<double>? faceEmbedding;
  final String? rack;
  final String? matchId;
  final Handover? hand;

  /// Found ids this lost report has already been told about.
  final List<String> notified;

  bool get isPerson => sub == RecSub.person;
  bool get isFound => kind == RecKind.found;
  bool get isValuable => cat?.isValuable ?? false;

  /// [wipeMedia] removes the photo and face data (person cases at closure).
  Rec copyWith({
    RecStatus? status,
    String? matchId,
    Handover? hand,
    List<String>? notified,
    bool wipeMedia = false,
  }) => Rec(
    id: id,
    kind: kind,
    sub: sub,
    status: status ?? this.status,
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
    photoPath: wipeMedia ? null : photoPath,
    faceEmbedding: wipeMedia ? null : faceEmbedding,
    rack: rack,
    matchId: matchId ?? this.matchId,
    hand: hand ?? this.hand,
    notified: notified ?? this.notified,
  );
}

/// A child's QR wrist band. The band itself carries only [token].
class Band {
  const Band({
    required this.token,
    required this.child,
    required this.age,
    required this.gender,
    required this.parent,
    required this.mobile,
    required this.gate,
    required this.at,
  });

  final String token;
  final String child;
  final int age;
  final Gender gender;
  final String parent;
  final Phone mobile;
  final String gate;
  final DateTime at;
}

class SmsLog {
  const SmsLog({
    required this.to,
    required this.body,
    required this.at,
    this.reportId,
  });

  final Phone to;
  final String body;
  final DateTime at;

  /// Lost report this message is about. Null for band messages, which name the
  /// child and so must not appear on public screens.
  final String? reportId;
}
