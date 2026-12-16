import 'package:timezone/data/latest_all.dart' as database;
import 'package:timezone/timezone.dart' as tz;

/// Converts an instant into an IANA operational time zone.
/// Resolving a zone never establishes business authorization.
abstract final class ClockTimezoneResolver {
  static const String customerZone = 'Asia/Manila';

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static void _initialize() {
    if (_initialized) return;

    database.initializeTimeZones();
    _initialized = true;
  }

  static tz.Location? resolve(String? identifier) {
    if (identifier == null ||
        identifier.isEmpty ||
        identifier != identifier.trim()) {
      return null;
    }

    _initialize();

    return tz.timeZoneDatabase.locations[identifier];
  }

  static tz.TZDateTime? convert(DateTime instant, String? identifier) {
    final location = resolve(identifier);

    if (location == null) return null;

    return tz.TZDateTime.from(instant.toUtc(), location);
  }

  static tz.TZDateTime customerTime(DateTime instant) {
    final result = convert(instant, customerZone);

    if (result == null) {
      throw StateError('Customer time zone unavailable');
    }

    return result;
  }
}
