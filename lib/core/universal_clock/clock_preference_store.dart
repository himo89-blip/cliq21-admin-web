import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive, device-local display preferences only.
///
/// Never store authentication tokens, financial data,
/// permissions or operational authority through this interface.
abstract interface class ClockPreferenceStore {
  Future<String?> readZone(String scope);

  Future<void> writeZone(String scope, String zone);

  Future<void> clearZone(String scope);
}

final class LocalClockPreferenceStore implements ClockPreferenceStore {
  LocalClockPreferenceStore({SharedPreferencesAsync? preferences})
    : _injectedPreferences = preferences;

  final SharedPreferencesAsync? _injectedPreferences;

  SharedPreferencesAsync? _ownedPreferences;

  SharedPreferencesAsync get _preferences =>
      _injectedPreferences ?? (_ownedPreferences ??= SharedPreferencesAsync());

  String _key(String scope) {
    if (!RegExp(r'^[a-zA-Z0-9._-]{1,80}$').hasMatch(scope)) {
      throw ArgumentError.value(
        scope,
        'scope',
        'Invalid clock preference scope',
      );
    }

    return 'cliq21.clock.v1.$scope.zone';
  }

  @override
  Future<String?> readZone(String scope) {
    return _preferences.getString(_key(scope));
  }

  @override
  Future<void> writeZone(String scope, String zone) {
    return _preferences.setString(_key(scope), zone);
  }

  @override
  Future<void> clearZone(String scope) {
    return _preferences.remove(_key(scope));
  }
}
