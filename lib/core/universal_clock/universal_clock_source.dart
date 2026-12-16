typedef UtcClockReader = DateTime Function();

/// Display-only clock. Never use for authorization,
/// payments, COD, wallets or authoritative event timestamps.
final class UniversalClockSource {
  UniversalClockSource({UtcClockReader? reader})
    : _reader = reader ?? DateTime.now;

  final UtcClockReader _reader;

  DateTime nowUtc() => _reader().toUtc();
}
