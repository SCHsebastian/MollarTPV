/// Application environment determines which URLs and configs are used.
enum AppEnvironment {
  /// Local development — may point to local mock servers.
  dev,

  /// Staging — internal testing environment.
  stage,

  /// Pre-production — AEAT sandbox (prewww2.aeat.es).
  pre,

  /// Production — real AEAT endpoints (www2.aeat.es).
  pro,
}
