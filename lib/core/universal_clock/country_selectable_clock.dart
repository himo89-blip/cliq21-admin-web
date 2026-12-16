import 'dart:async';

import 'package:flutter/material.dart';

import 'clock_country_directory.dart';
import 'clock_feature_flags.dart';
import 'clock_preference_store.dart';
import 'clock_timezone_resolver.dart';
import 'shared_clock_ticker.dart';
import 'universal_live_clock.dart';

/// Owns only personal display preference.
/// The caller retains all operational time authority.
final class CountrySelectableClock extends StatefulWidget {
  const CountrySelectableClock({
    super.key,
    required this.defaultOption,
    this.options = ClockCountryDirectory.global,
    this.enabled = ClockFeatureFlags.enabled,
    this.visible = true,
    this.allowSwitch = true,
    this.use24HourFormat = false,
    this.compactHeader = false,
    this.ticker,
    this.preferenceStore,
    this.preferenceScope,
  });

  final ClockCountryOption defaultOption;
  final List<ClockCountryOption> options;
  final bool enabled;
  final bool visible;
  final bool allowSwitch;
  final bool use24HourFormat;
  final bool compactHeader;
  final SharedClockTicker? ticker;

  /// Optional device-local preference persistence.
  /// Use stable presentation namespaces, never access credentials.
  final ClockPreferenceStore? preferenceStore;
  final String? preferenceScope;

  @override
  State<CountrySelectableClock> createState() => _CountrySelectableClockState();
}

final class _CountrySelectableClockState extends State<CountrySelectableClock> {
  ClockCountryOption? _personalSelection;
  bool _menuOpen = false;
  int _contextRevision = 0;
  int _preferenceRevision = 0;

  Future<void> _pendingWrite = Future<void>.value();

  bool get _canPersist =>
      widget.enabled &&
      widget.visible &&
      widget.allowSwitch &&
      widget.preferenceStore != null &&
      widget.preferenceScope != null;

  @override
  void initState() {
    super.initState();
    unawaited(_restorePreference());
  }

  ClockCountryOption? _findOption(String zone) {
    for (final option in widget.options) {
      if (option.zone == zone) return option;
    }

    return null;
  }

  Future<void> _restorePreference() async {
    if (!_canPersist) return;

    final store = widget.preferenceStore!;
    final scope = widget.preferenceScope!;
    final revision = ++_preferenceRevision;

    try {
      await _pendingWrite;

      if (!mounted || revision != _preferenceRevision || !_canPersist) {
        return;
      }

      final zone = await store.readZone(scope);

      if (!mounted ||
          revision != _preferenceRevision ||
          !_canPersist ||
          zone == null ||
          zone == widget.defaultOption.zone) {
        return;
      }

      final option = _findOption(zone);

      if (option == null || ClockTimezoneResolver.resolve(zone) == null) {
        return;
      }

      setState(() => _personalSelection = option);
    } catch (_) {
      // Storage failure must not block display rendering.
    }
  }

  void _savePreference(String? zone) {
    _preferenceRevision++;

    if (!_canPersist) return;

    final store = widget.preferenceStore!;
    final scope = widget.preferenceScope!;

    // Serialize writes so rapid selections retain
    // the most recently requested preference.
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        if (zone == null) {
          await store.clearZone(scope);
        } else {
          await store.writeZone(scope, zone);
        }
      } catch (_) {
        // Keep the in-session preference operational.
      }
    });
  }

  ClockCountryOption get _selected => widget.allowSwitch
      ? _personalSelection ?? widget.defaultOption
      : widget.defaultOption;

  @override
  void didUpdateWidget(covariant CountrySelectableClock oldWidget) {
    super.didUpdateWidget(oldWidget);

    final preferenceContextChanged =
        oldWidget.preferenceStore != widget.preferenceStore ||
        oldWidget.preferenceScope != widget.preferenceScope ||
        oldWidget.allowSwitch != widget.allowSwitch ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.visible != widget.visible ||
        oldWidget.defaultOption.zone != widget.defaultOption.zone ||
        !identical(oldWidget.options, widget.options);

    if (preferenceContextChanged) {
      _preferenceRevision++;
    }

    if (oldWidget.preferenceStore != widget.preferenceStore ||
        oldWidget.preferenceScope != widget.preferenceScope) {
      _personalSelection = null;
      _contextRevision++;
    }

    if (oldWidget.defaultOption.zone != widget.defaultOption.zone ||
        oldWidget.allowSwitch != widget.allowSwitch ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.visible != widget.visible ||
        !identical(oldWidget.options, widget.options)) {
      _contextRevision++;
    }

    final personal = _personalSelection;

    if (!widget.allowSwitch ||
        oldWidget.defaultOption.zone != widget.defaultOption.zone ||
        (personal != null &&
            !widget.options.any((option) => option.zone == personal.zone))) {
      _personalSelection = null;
    }
    if (preferenceContextChanged) {
      unawaited(_restorePreference());
    }
  }

  Future<void> _openCountryMenu() async {
    if (_menuOpen ||
        !widget.enabled ||
        !widget.visible ||
        !widget.allowSwitch) {
      return;
    }

    _menuOpen = true;

    final revision = _contextRevision;
    final defaultOption = widget.defaultOption;
    final selectedZone = _selected.zone;
    final available = List<ClockCountryOption>.of(widget.options);

    var query = '';

    try {
      final result = await showDialog<ClockCountryOption>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, updateMenu) {
              final matches = available
                  .where((option) => option.matches(query))
                  .toList();

              return Dialog(
                insetPadding: const EdgeInsets.all(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                    maxHeight: 480,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Select country or city',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Close country menu',
                              key: const ValueKey('clock.country.close'),
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        TextField(
                          key: const ValueKey('clock.country.search'),
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: 'Search country or city',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            updateMenu(() => query = value);
                          },
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount:
                                1 + (matches.isEmpty ? 1 : matches.length),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return ListTile(
                                  key: const ValueKey('clock.country.reset'),
                                  leading: const Icon(Icons.restart_alt),
                                  title: const Text('Reset to default'),
                                  subtitle: Text(defaultOption.label),
                                  onTap: () =>
                                      Navigator.of(dialogContext)
                                          .pop(defaultOption),
                                );
                              }

                              if (matches.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    'No matching countries',
                                    key: ValueKey('clock.country.empty'),
                                  ),
                                );
                              }

                              final option = matches[index - 1];

                              return ListTile(
                                key: ValueKey('clock.zone.${option.zone}'),
                                leading: Text(
                                  option.flag,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                title: Text(option.country),
                                subtitle: Text(option.city),
                                trailing: selectedZone == option.zone
                                    ? const Icon(Icons.check_circle)
                                    : null,
                                onTap: () =>
                                    Navigator.of(dialogContext).pop(option),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      if (!mounted ||
          result == null ||
          revision != _contextRevision ||
          !widget.enabled ||
          !widget.visible ||
          !widget.allowSwitch) {
        return;
      }

      if (result.zone == widget.defaultOption.zone) {
        setState(() => _personalSelection = null);
        _savePreference(null);
        return;
      }

      ClockCountryOption? currentOption;

      for (final option in widget.options) {
        if (option.zone == result.zone) {
          currentOption = option;
          break;
        }
      }

      if (currentOption == null ||
          ClockTimezoneResolver.resolve(currentOption.zone) == null) {
        return;
      }

      setState(() {
        _personalSelection = currentOption;
      });
      _savePreference(currentOption.zone);
    } finally {
      _menuOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return UniversalLiveClock(
      enabled: widget.enabled,
      visible: widget.visible,
      zoneIdentifier: selected.zone,
      countryLabel: selected.label,
      use24HourFormat: widget.use24HourFormat,
      compactHeader: widget.compactHeader,
      ticker: widget.ticker,
      onSwitchCountry: widget.allowSwitch ? _openCountryMenu : null,
    );
  }
}
