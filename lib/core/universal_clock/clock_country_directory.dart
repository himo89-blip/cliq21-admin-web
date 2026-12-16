part 'global_clock_country_data.dart';

final class ClockCountryOption {
  const ClockCountryOption({
    required this.flag,
    required this.country,
    required this.city,
    required this.zone,
  });

  final String flag;
  final String country;
  final String city;
  final String zone;

  String get label => '$flag $city';

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();

    return '$country $city $zone'.toLowerCase().contains(normalized);
  }
}

/// Initial configurable display directory.
/// This directory does not determine operational
/// country, pricing, permissions or authorization.
abstract final class ClockCountryDirectory {
  static const philippines = ClockCountryOption(
    flag: '🇵🇭',
    country: 'Philippines',
    city: 'Manila',
    zone: 'Asia/Manila',
  );

  static const initial = <ClockCountryOption>[
    philippines,
    ClockCountryOption(
      flag: '🇸🇦',
      country: 'Saudi Arabia',
      city: 'Riyadh',
      zone: 'Asia/Riyadh',
    ),
    ClockCountryOption(
      flag: '🇦🇪',
      country: 'United Arab Emirates',
      city: 'Dubai',
      zone: 'Asia/Dubai',
    ),
    ClockCountryOption(
      flag: '🇶🇦',
      country: 'Qatar',
      city: 'Doha',
      zone: 'Asia/Qatar',
    ),
    ClockCountryOption(
      flag: '🇰🇼',
      country: 'Kuwait',
      city: 'Kuwait City',
      zone: 'Asia/Kuwait',
    ),
    ClockCountryOption(
      flag: '🇧🇭',
      country: 'Bahrain',
      city: 'Manama',
      zone: 'Asia/Bahrain',
    ),
    ClockCountryOption(
      flag: '🇴🇲',
      country: 'Oman',
      city: 'Muscat',
      zone: 'Asia/Muscat',
    ),
    ClockCountryOption(
      flag: '🇸🇬',
      country: 'Singapore',
      city: 'Singapore',
      zone: 'Asia/Singapore',
    ),
    ClockCountryOption(
      flag: '🇯🇵',
      country: 'Japan',
      city: 'Tokyo',
      zone: 'Asia/Tokyo',
    ),
    ClockCountryOption(
      flag: '🇬🇧',
      country: 'United Kingdom',
      city: 'London',
      zone: 'Europe/London',
    ),
    ClockCountryOption(
      flag: '🇺🇸',
      country: 'United States',
      city: 'New York',
      zone: 'America/New_York',
    ),
    ClockCountryOption(
      flag: '🇺🇸',
      country: 'United States',
      city: 'Los Angeles',
      zone: 'America/Los_Angeles',
    ),
  ];

  /// Worldwide geographic display options.
  /// Initial priority entries remain first.
  static const global = <ClockCountryOption>[
    ...initial,
    ..._generatedGlobalOptions,
  ];
}
