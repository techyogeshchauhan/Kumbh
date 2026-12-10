import 'package:intl/intl.dart';

import '../domain/ids.dart';
import '../domain/kendras.dart';
import '../domain/matching.dart';
import '../domain/models.dart';
import '../domain/public_view.dart';
import '../l10n/gen/app_l10n.dart';
import 'language.dart';

/// Turns domain values into the words people read, for screens and SMS alike.
class Labels {
  Labels(this.language, this.kendras) : l = language.strings;

  final Language language;
  final AppL10n l;
  final KendraDirectory kendras;

  String kendraName(Kendra k) => language == Language.en ? k.nameEn : k.name;

  String kendra(String id) {
    if (id == webKendra) return l.kendraWeb;
    final k = kendras[id];
    return k == null ? id : l.kendraFull(kendraName(k), k.id);
  }

  String time(DateTime t) =>
      DateFormat('d MMM, h:mm a', l.localeName).format(t);

  String ago(DateTime t, DateTime now) {
    final m = (now.difference(t).inSeconds / 60).round();
    if (m < 60) return l.agoMinutes(m < 0 ? 0 : m);
    if (m < 1440) return l.agoHours((m / 60).round());
    return l.agoDays((m / 1440).round());
  }

  String person(int? age, Gender? gender) =>
      l.personLabel(personGroup(age, gender).name);

  String title(Rec r) => _title(r.sub, r.cat, r.color, r.age, r.gender);

  String publicTitle(PublicFound r) =>
      _title(r.sub, r.cat, r.color, r.age, r.gender);

  String _title(
    RecSub sub,
    ItemCat? cat,
    ItemColor? color,
    int? age,
    Gender? gender,
  ) {
    if (sub == RecSub.person) {
      final label = person(age, gender);
      return age == null ? label : l.titlePersonAge(label, age);
    }
    final name = l.catName((cat ?? ItemCat.other).name);
    return color == null ? name : '$name · ${l.colorName(color.name)}';
  }

  /// "बालक, लगभग 6 वर्ष, लाल स्वेटर: हर की पौड़ी (KP-1) पर सुरक्षित"
  String publicPersonLine(PublicFound r) {
    final clothes = r.clothes ?? '';
    final who = [publicTitle(r), if (clothes.isNotEmpty) clothes].join(', ');
    return l.psPersonSafe(who, kendra(r.kendra));
  }

  /// The safe is stored under its Hindi name.
  String rack(String rack) => rack == safeRack ? l.safeStorage : rack;

  /// Who received it. Only transfers to the police have no ID proof.
  String receiver(Handover h) => h.idType == null ? l.thanaTo : h.to;

  String status(Rec r) => switch (r.status) {
    RecStatus.open => l.statusOpen,
    RecStatus.closed => l.statusClosed,
    RecStatus.thana => l.statusThana,
    RecStatus.returned =>
      r.isPerson ? l.statusReturnedPerson : l.statusReturnedItem,
    RecStatus.stored => r.isPerson ? l.statusStoredPerson : l.statusStoredItem,
  };

  String reasons(MatchScore s) => s.reasons
      .map(
        (r) => switch (r) {
          MatchReason.token => l.whyToken,
          MatchReason.category => l.whyCategory,
          MatchReason.color => l.whyColor,
          MatchReason.age => l.whyAge,
          MatchReason.words => l.whyWords(s.words.take(3).join(', ')),
          MatchReason.time => l.whyTime,
          MatchReason.place => l.whyPlace,
        },
      )
      .join(', ');

  /// Text for the mela's loudspeaker (PA) desk.
  String announcement(Rec r) {
    final clothes = r.clothes ?? '';
    final pname = r.pname ?? '';
    final gender = (r.gender ?? Gender.m).name;
    final label = l.paPerson(personGroup(r.age, r.gender).name);
    final wearing = clothes.isEmpty ? '' : l.paWearing(clothes);
    if (r.age == null) {
      if (r.isFound) {
        return l.paFoundNoAge(label, wearing, kendra(r.kendra), gender);
      }
      return language == Language.en
          ? l.paLostNoAge(
              label,
              pname.isEmpty ? '' : l.paNamed(pname),
              wearing,
              kendra(r.place),
              gender,
            )
          : l.paLostNoAge(
              pname.isEmpty ? label : '$label ($pname)',
              '',
              wearing,
              kendra(r.place),
              gender,
            );
    }
    final age = r.age.toString();
    return r.isFound
        ? l.paFound(age, gender, label, wearing, kendra(r.kendra))
        : l.paLost(
            pname.isEmpty ? '' : l.paNamed(pname),
            gender,
            age,
            label,
            wearing,
            kendra(r.place),
          );
  }
}
