/// Turns Devanagari digits into ASCII ones, one character for one character.
String asciiDigits(String s) => s.replaceAllMapped(
  RegExp('[०-९]'),
  (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x0966 + 0x30),
);

final _longNumber = RegExp(
  r'(?<![a-z0-9])(?:'
  r'[a-z]{2}[ -]?\d{2}[ -]?\d{11}' // driving licence
  r'|[a-z]{3}\d{7}' // voter ID
  r'|[a-z]{5}\d{4}[a-z]' // PAN
  r'|[a-z]\d{7}' // passport
  r'|\d(?:[ -]?\d){9,}' // phone, Aadhaar, ration card, account number
  r')(?![a-z0-9])',
  caseSensitive: false,
);

/// Masks phone and ID numbers that someone typed into a free-text field,
/// keeping the last four characters. Run on every free-text field before it is
/// stored, so a full number never reaches the database.
String redactNumbers(String text) {
  final ascii = asciiDigits(text);
  final out = StringBuffer();
  var end = 0;
  for (final m in _longNumber.allMatches(ascii)) {
    final chars = m[0]!.replaceAll(RegExp('[ -]'), '');
    out
      ..write(text.substring(end, m.start))
      ..write('x' * (chars.length - 4))
      ..write(chars.substring(chars.length - 4));
    end = m.end;
  }
  out.write(text.substring(end));
  return out.toString();
}
