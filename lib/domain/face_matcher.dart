import 'dart:typed_data';

import 'models.dart';

/// Outcome of comparing two faces. The cut-offs between these belong to the
/// implementation and must be measured on test photos, not guessed.
enum FaceVerdict { strong, possible, different }

class FaceComparison {
  const FaceComparison(this.verdict, this.similarity);

  final FaceVerdict verdict;

  /// 0..1, shown to the operator as a percentage.
  final double similarity;
}

/// Face matching between kendra photos. Not built yet: see CLAUDE.md §7.
///
/// Whoever implements this must keep the safeguards from the GARURA deck:
/// search only inside an open case, only after the family's consent, with an
/// operator confirming every match by eye. A face match may raise the score
/// but never replaces a verification step. Embeddings go in
/// [Rec.faceEmbedding], which is wiped when the case closes.
abstract interface class FaceMatcher {
  /// Embedding of the single face in a JPEG, or null if there is not exactly
  /// one usable face.
  Future<List<double>?> embed(Uint8List jpeg);

  FaceComparison compare(List<double> a, List<double> b);
}
