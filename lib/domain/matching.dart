import 'dart:math';

import 'kendras.dart';
import 'models.dart';

abstract final class MatchRules {
  /// Pairs at or above this are shown to staff.
  static const showAt = 45;

  /// Pairs at or above this send the reporter an SMS, once per pair.
  static const notifyAt = 60;
}

enum MatchReason { token, category, color, age, words, time, place }

class MatchScore {
  const MatchScore(this.value, this.reasons, [this.words = const []]);

  /// 0..99, or 100 when the QR band tokens are equal.
  final int value;
  final List<MatchReason> reasons;

  /// Words both descriptions share.
  final List<String> words;
}

class MatchPair {
  const MatchPair(this.lost, this.found, this.score);

  final Rec lost;
  final Rec found;
  final MatchScore score;
}

const _stopWords = {
  'का', 'की', 'के', 'है', 'में', 'और', 'से', 'एक', 'वाला', 'वाली', 'वाले', //
  'पर', 'हुआ', 'हुई', 'था', 'थी', 'नाम', 'रंग', 'the', 'and', 'with',
};

final _notWord = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Distinct words of a description, longer than two characters, without
/// Hindi/English stop words.
List<String> tokenize(String text) => text
    .toLowerCase()
    .split(_notWord)
    .where((w) => w.length > 2 && !_stopWords.contains(w))
    .toSet()
    .toList();

/// Port of the prototype's `score()`. See CLAUDE.md §6.
class MatchEngine {
  const MatchEngine(this.kendras);

  final KendraDirectory kendras;

  /// Null means the two can never be the same thing or person.
  MatchScore? score(Rec lost, Rec found) {
    if (lost.sub != found.sub) return null;
    var s = 0;
    final why = <MatchReason>[];

    if (lost.sub == RecSub.item) {
      if (lost.cat != found.cat) return null;
      s += 40;
      why.add(MatchReason.category);
      if (lost.color != null && lost.color == found.color) {
        s += 20;
        why.add(MatchReason.color);
      }
    } else {
      final token = lost.token ?? '';
      if (token.isNotEmpty && token == found.token) {
        return const MatchScore(100, [MatchReason.token]);
      }
      if (lost.gender != null &&
          found.gender != null &&
          lost.gender != found.gender) {
        return null;
      }
      s += 15;
      if (lost.age != null && found.age != null) {
        final diff = (lost.age! - found.age!).abs();
        if (diff > 6) return null;
        if (diff <= 2) {
          s += 30;
          why.add(MatchReason.age);
        } else {
          s += 10;
        }
      }
    }

    final foundWords = tokenize(_text(found)).toSet();
    final common = tokenize(_text(lost)).where(foundWords.contains).toList();
    if (common.isNotEmpty) {
      s += min(25, common.length * 8);
      why.add(MatchReason.words);
    }

    if (lost.time.difference(found.time) > const Duration(hours: 3)) {
      s -= 25;
    } else {
      s += 10;
      why.add(MatchReason.time);
    }

    final km = kendras.distanceKm(lost.place, found.place);
    if (km < 1) {
      s += 10;
      why.add(MatchReason.place);
    } else if (km < 3) {
      s += 5;
    }

    return MatchScore(s.clamp(0, 99), why, common);
  }

  /// Every open report against everything stored, best first.
  List<MatchPair> candidates(Iterable<Rec> recs) {
    final found = recs.where((r) => r.status == RecStatus.stored).toList();
    return _sorted([
      for (final l in recs)
        if (l.status == RecStatus.open) ...pairs(l, found),
    ]);
  }

  /// What is stored at any kendra that could belong to one report.
  List<MatchPair> candidatesFor(Rec lost, Iterable<Rec> recs) => _sorted(
    pairs(lost, recs.where((r) => r.status == RecStatus.stored)).toList(),
  );

  Iterable<MatchPair> pairs(
    Rec lost,
    Iterable<Rec> found, {
    int atLeast = MatchRules.showAt,
  }) sync* {
    for (final f in found) {
      final m = score(lost, f);
      if (m != null && m.value >= atLeast) yield MatchPair(lost, f, m);
    }
  }

  static String _text(Rec r) => '${r.desc} ${r.clothes ?? ''} ${r.pname ?? ''}';

  /// Stable, so equal scores keep the register order.
  static List<MatchPair> _sorted(List<MatchPair> list) {
    final indexed = list.indexed.toList()
      ..sort((a, b) {
        final byScore = b.$2.score.value.compareTo(a.$2.score.value);
        return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
      });
    return [for (final (_, p) in indexed) p];
  }
}
