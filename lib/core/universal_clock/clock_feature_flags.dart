abstract final class ClockFeatureFlags {
  static const bool enabled = bool.fromEnvironment(
    'CLIQ21_UNIVERSAL_CLOCK_ENABLED',
    defaultValue: false,
  );
}
