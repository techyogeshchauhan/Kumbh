import 'dart:math';

import 'models.dart';

/// Stored value of [Rec.rack] for valuables.
const safeRack = 'तिजोरी';

/// Next register id for a kendra: `KP-1` + found -> `KP1-F-0004`.
String nextRecordId(String kendra, RecKind kind, Iterable<String> existing) {
  final prefix =
      '${kendra.replaceAll('-', '')}-${kind == RecKind.found ? 'F' : 'L'}-';
  final last = existing
      .where((id) => id.startsWith(prefix))
      .map((id) => int.parse(id.substring(prefix.length)))
      .fold(0, max);
  return '$prefix${'${last + 1}'.padLeft(4, '0')}';
}

/// [registeredHere] is how many records this kendra already has.
String rackFor(ItemCat cat, int registeredHere) =>
    cat.isValuable ? safeRack : 'R-${1 + registeredHere % 12}';

/// No 0/O, 1/I/L: tokens are read aloud and typed by hand.
const _tokenChars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// A fresh band token such as `7Q4-XK9`.
String newBandToken(Set<String> issued, [Random? random]) {
  final rnd = random ?? Random.secure();
  String three() => List.generate(
    3,
    (_) => _tokenChars[rnd.nextInt(_tokenChars.length)],
  ).join();
  String token;
  do {
    token = '${three()}-${three()}';
  } while (issued.contains(token));
  return token;
}

/// Upper-cases a typed token and adds a forgotten hyphen.
String normalizeToken(String raw) {
  final t = raw.trim().toUpperCase();
  return RegExp(r'^[A-Z0-9]{6}$').hasMatch(t)
      ? '${t.substring(0, 3)}-${t.substring(3)}'
      : t;
}

String newOtp([Random? random]) =>
    '${1000 + (random ?? Random.secure()).nextInt(9000)}';
