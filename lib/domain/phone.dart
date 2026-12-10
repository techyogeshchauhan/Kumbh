import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'redact.dart';

String _clean(String raw) => asciiDigits(raw).replaceAll(RegExp(r'[\s-]'), '');

bool isValidMobile(String raw) => RegExp(r'^\d{10}$').hasMatch(_clean(raw));

/// A mobile number after it has been masked. The full number is dropped as
/// soon as it is parsed: [masked] is what people see, and [hash] only lets the
/// app recognise the same number again ("find my report by mobile").
///
/// The demo simulates SMS, so nothing needs the full number. A real deployment
/// has to hold it in the server's SMS service, not in this app.
class Phone {
  const Phone._(this.masked, this.hash);

  /// Throws [FormatException] unless [raw] is a 10-digit number. [key] is the
  /// random key of this installation.
  factory Phone.parse(String raw, List<int> key) {
    final n = _clean(raw);
    if (!isValidMobile(n)) {
      throw const FormatException('mobile number must have 10 digits');
    }
    return Phone._(
      '${n.substring(0, 2)}xxxxxx${n.substring(8)}',
      Hmac(sha256, key).convert(utf8.encode(n)).toString(),
    );
  }

  factory Phone.fromJson(Map<String, dynamic> j) =>
      Phone._(j['masked'] as String, j['hash'] as String);

  final String masked;
  final String hash;

  Map<String, dynamic> toJson() => {'masked': masked, 'hash': hash};

  @override
  bool operator ==(Object other) => other is Phone && other.hash == hash;

  @override
  int get hashCode => hash.hashCode;

  @override
  String toString() => masked;
}
