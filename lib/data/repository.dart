import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../app/labels.dart';
import '../app/language.dart';
import '../domain/ids.dart';
import '../domain/kendras.dart';
import '../domain/matching.dart';
import '../domain/models.dart';
import '../domain/phone.dart';
import '../domain/redact.dart';
import '../domain/verification.dart';
import 'db.dart';
import 'photo_store.dart';
import 'seed.dart';

/// What the found / lost form collects. [mobile] is the number as typed; it is
/// masked before anything is written.
class RecDraft {
  const RecDraft({
    required this.kind,
    required this.sub,
    required this.time,
    required this.place,
    required this.desc,
    this.brand = '',
    this.secret = '',
    this.cat,
    this.color,
    this.age,
    this.gender,
    this.clothes = '',
    this.pname = '',
    this.token = '',
    this.name = '',
    this.mobile = '',
    this.photo,
  });

  final RecKind kind;
  final RecSub sub;
  final DateTime time;
  final String place;
  final String desc;
  final String brand;
  final String secret;
  final ItemCat? cat;
  final ItemColor? color;
  final int? age;
  final Gender? gender;
  final String clothes;
  final String pname;
  final String token;
  final String name;
  final String mobile;
  final Uint8List? photo;
}

class BandDraft {
  const BandDraft({
    required this.parent,
    required this.mobile,
    required this.child,
    required this.age,
    required this.gender,
    required this.gate,
  });

  final String parent;
  final String mobile;
  final String child;
  final int age;
  final Gender gender;
  final String gate;
}

/// Thrown when a handover or transfer is not allowed by the rules.
class NotAllowed implements Exception {
  const NotAllowed(this.reason);

  final String reason;

  @override
  String toString() => 'NotAllowed: $reason';
}

/// The shared register. Every rule that protects a person or an item is
/// enforced here as well as in the UI.
class KendraRepository {
  KendraRepository({
    required this.db,
    required this.photos,
    required this.config,
    this.now = DateTime.now,
    this.requireStaffIdentity = false,
  }) : _kendras = config.kendras,
       labels = Labels(Language.hi, config.kendras);

  final AppDb db;
  final PhotoStore photos;
  final AppConfig config;
  final DateTime Function() now;
  final bool requireStaffIdentity;
  Set<String> _caseAssignments = {};
  DateTime? _caseAccessUntil;

  void setCaseAccess(Set<String> assignments) {
    _caseAssignments = Set.unmodifiable(assignments);
    _caseAccessUntil = now().add(const Duration(seconds: 45));
  }

  bool get _hasCaseAccess =>
      _caseAssignments.isNotEmpty &&
      (_caseAccessUntil?.isAfter(now()) ?? false);

  void _requireCaseAccess([String? kendra]) {
    if (!requireStaffIdentity) return;
    if (!_hasCaseAccess ||
        (kendra != null &&
            kendra != webKendra &&
            !_caseAssignments.contains(kendra))) {
      throw const NotAllowed('staff access required for this kendra');
    }
  }

  KendraDirectory _kendras;
  final _kendrasStream = StreamController<KendraDirectory>.broadcast();

  KendraDirectory get kendras => _kendras;
  MatchEngine get matcher => MatchEngine(_kendras);
  Stream<KendraDirectory> watchKendras() async* {
    yield _kendras;
    yield* _kendrasStream.stream;
  }

  /// Wording of new SMS. Follows the language of the app.
  Labels labels;
  Language get language => labels.language;

  late final List<int> _phoneKey;

  static const _smsShown = 40;

  /// Call once before anything else. Fills an empty database with sample data.
  Future<void> init() async {
    final saved = Language.values.asNameMap()[await db.setting('language')];
    if (saved != null) labels = Labels(saved, _kendras);
    final cachedDir = await db.setting('control.directory.latest');
    if (cachedDir != null) {
      try {
        applyDirectoryJson(jsonDecode(cachedDir) as Map<String, dynamic>);
      } catch (_) {
        /* Keep bundled kendras when cached directory is malformed. */
      }
    }
    final stored = await db.setting('phoneKey');
    if (stored != null) {
      _phoneKey = base64Decode(stored);
      return;
    }
    final rnd = Random.secure();
    _phoneKey = List.generate(32, (_) => rnd.nextInt(256));
    await db.transaction(() async {
      await db.putSetting('phoneKey', base64Encode(_phoneKey));
      await _insertSeed();
    });
  }

  /// Merges live kendra entries from the Control Room directory while keeping
  /// any bundled kendra IDs so historical records retain their labels.
  void applyDirectoryJson(Map<String, dynamic> json) {
    final raw = json['kendras'];
    if (raw is! List) return;
    final parsed = <Kendra>[];
    final seen = <String>{};
    for (final entry in raw) {
      if (entry is! Map) continue;
      final id = entry['id'];
      final name = entry['name'];
      final nameEn = entry['nameEn'];
      final lat = entry['lat'];
      final lng = entry['lng'];
      if (id is! String ||
          name is! String ||
          nameEn is! String ||
          lat is! num ||
          lng is! num) {
        continue;
      }
      if (seen.add(id)) {
        parsed.add(
          Kendra(
            id: id,
            name: name,
            nameEn: nameEn,
            lat: lat.toDouble(),
            lng: lng.toDouble(),
          ),
        );
      }
    }
    if (parsed.isEmpty) return;
    for (final bundled in config.kendras.all) {
      if (seen.add(bundled.id)) parsed.add(bundled);
    }
    _kendras = KendraDirectory(parsed);
    labels = Labels(language, _kendras);
    if (!_kendrasStream.isClosed) _kendrasStream.add(_kendras);
  }

  /// Sample data nobody has worked with yet is replaced by the sample data of
  /// the new language. Real entries are never touched.
  Future<void> setLanguage(Language language) async {
    final changed = language != this.language;
    labels = Labels(language, _kendras);
    await db.transaction(() async {
      await db.putSetting('language', language.name);
      if (changed && await _isUntouched()) await _restoreSeed();
    });
  }

  Future<bool> _isUntouched() async {
    final seed = buildSeed(now(), _phoneKey, language);
    final recs = await db.select(db.recs).get();
    final seedStatus = {for (final r in seed.recs) r.id: r.status};
    return recs.length == seed.recs.length &&
        recs.every((r) => seedStatus[r.id] == r.status) &&
        await db.bands.count().getSingle() == seed.bands.length &&
        await db.smsLogs.count().getSingle() == 0;
  }

  Phone phone(String raw) => Phone.parse(raw, _phoneKey);

  // ---------------------------------------------------------------- reading

  Stream<List<Rec>> watchRecs() => _recsInOrder().watch().map((rows) {
    if (!requireStaffIdentity) return rows;
    if (_hasCaseAccess) {
      return rows
          .where(
            (r) => r.kendra == webKendra || _caseAssignments.contains(r.kendra),
          )
          .toList();
    }
    return rows
        .map(
          (r) => Rec(
            id: r.id,
            kind: r.kind,
            sub: r.sub,
            status: r.status,
            time: r.time,
            created: r.created,
            place: r.place,
            kendra: r.kendra,
            desc: r.desc,
            cat: r.cat,
            color: r.color,
            age: r.age,
            gender: r.gender,
            clothes: r.clothes,
            mobile: r.kind == RecKind.lost ? r.mobile : null,
            photoPath: r.isFound && !r.isPerson ? r.photoPath : null,
          ),
        )
        .toList();
  });

  Stream<List<Band>> watchBands() =>
      (db.select(db.bands)..orderBy([(b) => OrderingTerm.desc(b.at)]))
          .watch()
          .asyncMap((rows) async {
            if (!requireStaffIdentity) return rows;
            if (!_hasCaseAccess) return <Band>[];
            return [
              for (final band in rows)
                if (_caseAssignments.contains(
                  await db.setting('band.kendra.${band.token}'),
                ))
                  band,
            ];
          });

  Stream<List<SmsLog>> watchSms() =>
      (db.select(db.smsLogs)
            ..orderBy([(s) => OrderingTerm.desc(s.id)])
            ..limit(_smsShown))
          .watch()
          .map((rows) {
            if (!requireStaffIdentity) return rows;
            return rows.where((log) {
              final id = log.reportId;
              if (id == null) return false;
              if (id.startsWith('$webKendra-')) return true;
              return _hasCaseAccess &&
                  _caseAssignments.any(
                    (kendra) => id.startsWith('${kendra.replaceAll('-', '')}-'),
                  );
            }).toList();
          });

  /// Order of registration.
  SimpleSelectStatement<$RecsTable, Rec> _recsInOrder() =>
      db.select(db.recs)..orderBy([(r) => OrderingTerm.asc(r.rowId)]);

  Future<Rec> _rec(String id) async {
    _requireCaseAccess();
    final rec = await (db.select(
      db.recs,
    )..where((r) => r.id.equals(id))).getSingle();
    _requireCaseAccess(rec.kendra);
    return rec;
  }

  Future<Band?> _band(String token) async {
    if (requireStaffIdentity &&
        (!_hasCaseAccess ||
            !_caseAssignments.contains(
              await db.setting('band.kendra.$token'),
            ))) {
      return null;
    }
    return (db.select(
      db.bands,
    )..where((b) => b.token.equals(token))).getSingleOrNull();
  }

  // ---------------------------------------------------------------- writing

  /// Registers something found or lost at [kendra] ([webKendra] for pilgrims),
  /// matches it against the register and informs reporters. Returns the record
  /// and how many reports were told about a new match.
  Future<(Rec, int)> register(RecDraft d, {required String kendra}) async {
    final isItem = d.sub == RecSub.item;
    final isFound = d.kind == RecKind.found;
    if (isFound || kendra != webKendra) _requireCaseAccess(kendra);
    if (requireStaffIdentity && isFound && kendra == webKendra) {
      throw const NotAllowed('found cases require an assigned kendra');
    }
    final mobile = d.mobile.trim().isEmpty ? null : phone(d.mobile);
    if (!isFound && mobile == null) {
      throw const FormatException('a lost report needs a mobile number');
    }
    final photoPath = d.photo == null ? null : await photos.save(d.photo!);

    try {
      return await db.transaction(() async {
        final all = await _recsInOrder().get();
        final cat = isItem ? d.cat ?? ItemCat.other : null;
        final rec = Rec(
          id: nextRecordId(kendra, d.kind, all.map((r) => r.id)),
          kind: d.kind,
          sub: d.sub,
          status: isFound ? RecStatus.stored : RecStatus.open,
          time: d.time,
          created: now(),
          place: d.place,
          kendra: kendra,
          desc: [
            _clean(d.desc),
            if (isItem) _clean(d.brand),
          ].where((s) => s.isNotEmpty).join(' · '),
          secret: isItem && isFound ? _clean(d.secret) : null,
          cat: cat,
          color: isItem ? d.color : null,
          rack: isItem && isFound
              ? rackFor(cat!, all.where((r) => r.kendra == kendra).length)
              : null,
          age: isItem ? null : d.age,
          gender: isItem ? null : d.gender,
          clothes: isItem ? null : _clean(d.clothes),
          pname: isItem ? null : _clean(d.pname),
          token: isItem || d.token.trim().isEmpty
              ? null
              : normalizeToken(d.token),
          name: _clean(d.name),
          mobile: mobile,
          photoPath: photoPath,
        );
        await db.into(db.recs).insert(rec.toInsertable());

        if (!isFound) {
          await _sms(mobile!, labels.l.smsLostSaved(rec.id), reportId: rec.id);
        }
        if (isFound && rec.token != null) {
          final band = await _band(rec.token!);
          if (band != null) {
            await _sms(
              band.mobile,
              labels.l.smsBandSafe(
                band.child,
                labels.kendra(kendra),
                band.token,
              ),
            );
          }
        }
        final matchable = requireStaffIdentity && kendra != webKendra
            ? all
                  .where(
                    (r) =>
                        r.kendra == webKendra ||
                        _caseAssignments.contains(r.kendra),
                  )
                  .toList()
            : all;
        return (rec, await _notifyMatches(rec, matchable));
      });
    } catch (_) {
      if (photoPath != null) await photos.delete(photoPath);
      rethrow;
    }
  }

  /// SMS to reporters whose report scores high enough, once per pair.
  Future<int> _notifyMatches(Rec added, List<Rec> others) async {
    final pairs = added.isFound
        ? others
              .where((r) => r.status == RecStatus.open)
              .expand(
                (l) => matcher.pairs(l, [added], atLeast: MatchRules.notifyAt),
              )
        : matcher.pairs(
            added,
            others.where((r) => r.status == RecStatus.stored),
            atLeast: MatchRules.notifyAt,
          );
    final told = <String, List<String>>{};
    var count = 0;
    for (final MatchPair(:lost, :found) in pairs) {
      final ids = told.putIfAbsent(lost.id, () => [...lost.notified]);
      if (ids.contains(found.id)) continue;
      ids.add(found.id);
      count++;
      await _sms(
        lost.mobile!,
        labels.l.smsMatch(lost.id, found.sub.name, labels.kendra(found.kendra)),
        reportId: lost.id,
      );
    }
    for (final MapEntry(:key, :value) in told.entries) {
      await (db.update(db.recs)..where((r) => r.id.equals(key))).write(
        RecsCompanion(notified: Value(value)),
      );
    }
    return count;
  }

  /// Sends an OTP to the number on the lost report and returns it, so the
  /// checklist can compare what the claimant reads out.
  Future<String> sendOtp(String lostId) async {
    final lost = await _rec(lostId);
    final otp = newOtp();
    await _sms(lost.mobile!, labels.l.smsOtp(otp), reportId: lost.id);
    return otp;
  }

  /// Closes both records. Throws [NotAllowed] unless every required step of
  /// the checklist has passed, whatever the UI did.
  Future<Rec> handOver({
    required String lostId,
    required String foundId,
    required Verification verification,
    Uint8List? photo,
  }) async {
    final photoPath = photo == null ? null : await photos.save(photo);
    final List<String> wiped;
    final Rec closed;
    try {
      (closed, wiped) = await db.transaction(() async {
        final lost = await _rec(lostId);
        final found = await _rec(foundId);
        if (lost.status != RecStatus.open || found.status != RecStatus.stored) {
          throw const NotAllowed('record is already closed');
        }
        if (lost.sub != found.sub) {
          throw const NotAllowed('an item report cannot release a person');
        }
        if (!verification.check(found).canHandOver) {
          throw const NotAllowed('verification is not complete');
        }

        final at = now();
        final person = found.isPerson;
        final newFound = found.copyWith(
          status: RecStatus.returned,
          matchId: lost.id,
          wipeMedia: person,
          hand: Handover(
            to: lost.name,
            mobile: lost.mobile,
            idType: verification.idType,
            idLast4: verification.idLast4,
            officer: _clean(verification.officer),
            supervisor: found.isValuable
                ? _clean(verification.supervisor)
                : null,
            at: at,
            photoPath: person ? null : photoPath,
          ),
        );
        await _replace(newFound);
        await _replace(
          lost.copyWith(
            status: RecStatus.closed,
            matchId: found.id,
            wipeMedia: person,
          ),
        );
        await _sms(
          lost.mobile!,
          labels.l.smsHandover(
            found.sub.name,
            found.id,
            labels.kendra(found.kendra),
            labels.time(at),
          ),
          reportId: lost.id,
        );
        return (
          newFound,
          [
            if (person) ...[?lost.photoPath, ?found.photoPath, ?photoPath],
          ],
        );
      });
    } catch (_) {
      if (photoPath != null) await photos.delete(photoPath);
      rethrow;
    }
    for (final path in wiped) {
      await photos.delete(path);
    }
    return closed;
  }

  bool canSendToThana(Rec r) =>
      r.isFound &&
      !r.isPerson &&
      r.status == RecStatus.stored &&
      now().difference(r.time) > config.unclaimedAfter;

  Future<void> sendToThana(String id) => db.transaction(() async {
    final r = await _rec(id);
    if (!canSendToThana(r)) throw const NotAllowed('item is not overdue');
    await _replace(
      r.copyWith(
        status: RecStatus.thana,
        hand: Handover(to: labels.l.thanaTo, at: now()),
      ),
    );
  });

  Future<Band> issueBand(BandDraft d, {String? kendra}) =>
      db.transaction(() async {
        _requireCaseAccess(kendra);
        if (requireStaffIdentity && (kendra == null || kendra == webKendra)) {
          throw const NotAllowed('wristbands require an assigned kendra');
        }
        final issued = await db.select(db.bands).map((b) => b.token).get();
        final band = Band(
          token: newBandToken(issued.toSet()),
          child: _clean(d.child),
          age: d.age,
          gender: d.gender,
          parent: _clean(d.parent),
          mobile: phone(d.mobile),
          gate: _clean(d.gate),
          at: now(),
        );
        await db.into(db.bands).insert(band.toInsertable());
        if (kendra != null) {
          await db.putSetting('band.kendra.${band.token}', kendra);
        }
        await _sms(band.mobile, labels.l.smsBandIssued(band.child, band.token));
        return band;
      });

  /// Tells the parents that their child is safe at [kendra].
  Future<void> alertFamily(Band band, {required String kendra}) async {
    _requireCaseAccess(kendra);
    if (requireStaffIdentity && await _band(band.token) == null) {
      throw const NotAllowed('wristband workspace access required');
    }
    await _sms(
      band.mobile,
      labels.l.smsBandAlert(band.child, labels.kendra(kendra), band.token),
    );
  }

  /// Back to the sample data: removes every record, message and photo.
  Future<void> reset() async {
    if (requireStaffIdentity) {
      throw const NotAllowed('reset is available in demo mode');
    }
    await db.transaction(_restoreSeed);
    await photos.deleteAll();
  }

  Future<void> _restoreSeed() async {
    await db.delete(db.recs).go();
    await db.delete(db.bands).go();
    await db.delete(db.smsLogs).go();
    await _insertSeed();
  }

  Future<void> _insertSeed() async {
    final seed = buildSeed(now(), _phoneKey, language);
    await db.batch((b) {
      b
        ..insertAll(db.recs, seed.recs.map((r) => r.toInsertable()))
        ..insertAll(db.bands, seed.bands.map((x) => x.toInsertable()));
    });
  }

  /// Writes nulls too, which is what clears a wiped photo.
  Future<void> _replace(Rec r) => db.update(db.recs).replace(r.toInsertable());

  Future<void> _sms(Phone to, String body, {String? reportId}) => db
      .into(db.smsLogs)
      .insert(
        SmsLogsCompanion.insert(
          to: to,
          body: body,
          at: now(),
          reportId: Value(reportId),
        ),
      );

  static String _clean(String s) => redactNumbers(s.trim());
}
