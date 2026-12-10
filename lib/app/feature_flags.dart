/// Switches for parts that are not ready. Turn on with
/// `--dart-define=FACE_MATCH=true`.
abstract final class FeatureFlags {
  /// No effect yet: there is no `FaceMatcher` implementation (CLAUDE.md §7).
  static const faceMatch = bool.fromEnvironment('FACE_MATCH');
}
