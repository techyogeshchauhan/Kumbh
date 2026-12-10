import 'models.dart';

/// The part of a found record that pilgrims may see.
///
/// Public screens receive this instead of [Rec], so secret details, the rack,
/// the finder, and a found person's name, photo and notes cannot leak there.
class PublicFound {
  const PublicFound._({
    required this.id,
    required this.sub,
    required this.kendra,
    required this.place,
    required this.time,
    this.desc = '',
    this.cat,
    this.color,
    this.age,
    this.gender,
    this.clothes,
    this.photoPath,
  });

  /// Null unless [r] is currently kept at a kendra.
  static PublicFound? of(Rec r) {
    if (r.kind != RecKind.found || r.status != RecStatus.stored) return null;
    if (r.isPerson) {
      return PublicFound._(
        id: r.id,
        sub: r.sub,
        kendra: r.kendra,
        place: r.place,
        time: r.time,
        age: r.age,
        gender: r.gender,
        clothes: r.clothes,
      );
    }
    return PublicFound._(
      id: r.id,
      sub: r.sub,
      kendra: r.kendra,
      place: r.place,
      time: r.time,
      desc: r.desc,
      cat: r.cat,
      color: r.color,
      // A photo of papers can show a full ID number, and a photo of a valuable
      // gives away the very details the claimant is asked about.
      photoPath: r.cat == ItemCat.docs || r.isValuable ? null : r.photoPath,
    );
  }

  final String id;
  final RecSub sub;
  final String kendra;
  final String place;
  final DateTime time;
  final String desc;
  final ItemCat? cat;
  final ItemColor? color;
  final int? age;
  final Gender? gender;
  final String? clothes;
  final String? photoPath;

  bool get isPerson => sub == RecSub.person;
}
