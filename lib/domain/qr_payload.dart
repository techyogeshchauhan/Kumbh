import 'ids.dart';

enum QrKind { record, band, receipt }

/// What the app's QR codes contain: an id or a token, never personal data.
class QrPayload {
  const QrPayload._(this.kind, this.value, [this.lostId]);

  /// Tag on a found item or person.
  factory QrPayload.record(String id) => QrPayload._(QrKind.record, id);

  /// Child's wrist band.
  factory QrPayload.band(String token) => QrPayload._(QrKind.band, token);

  factory QrPayload.receipt(String foundId, String lostId) =>
      QrPayload._(QrKind.receipt, foundId, lostId);

  static final _id = RegExp(r'^(?:KP\d+|WEB)-[FL]-\d{4,}$');
  static final _token = RegExp(r'^[A-HJKMNP-Z2-9]{3}-[A-HJKMNP-Z2-9]{3}$');

  /// Reads a scanned code, or an id or token typed by hand. Null when it is
  /// not one of ours.
  static QrPayload? parse(String raw) {
    final s = raw.trim().toUpperCase();
    if (s.startsWith('KP27-RCPT:')) {
      final ids = s.substring('KP27-RCPT:'.length).split(':');
      return ids.length == 2 && ids.every(_id.hasMatch)
          ? QrPayload.receipt(ids[0], ids[1])
          : null;
    }
    final body = s.startsWith('KP27:') ? s.substring('KP27:'.length) : s;
    if (_id.hasMatch(body)) return QrPayload.record(body);
    final token = normalizeToken(body);
    return _token.hasMatch(token) ? QrPayload.band(token) : null;
  }

  final QrKind kind;

  /// Record id, band token, or the found id of a receipt.
  final String value;
  final String? lostId;

  String encode() =>
      kind == QrKind.receipt ? 'KP27-RCPT:$value:$lostId' : 'KP27:$value';

  @override
  bool operator ==(Object other) =>
      other is QrPayload &&
      other.kind == kind &&
      other.value == value &&
      other.lostId == lostId;

  @override
  int get hashCode => Object.hash(kind, value, lostId);
}
