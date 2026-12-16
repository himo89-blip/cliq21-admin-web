import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'universal_clock_source.dart';

/// Display-only shared clock.
///
/// Consumers must subscribe only while their clock is visible.
/// Never use this ticker for payment, authorization,
/// COD, wallet, audit or authoritative transaction timing.
final class SharedClockTicker extends ChangeNotifier
    with WidgetsBindingObserver
    implements ValueListenable<DateTime> {
  SharedClockTicker({UniversalClockSource? source})
    : _source = source ?? UniversalClockSource();

  /// Lazy shared instance for the application runtime.
  static final SharedClockTicker shared = SharedClockTicker();

  final UniversalClockSource _source;

  WidgetsBinding? _binding;
  Timer? _timer;
  DateTime? _currentUtc;

  bool _foreground = false;
  bool _disposed = false;

  bool get isRunning => _timer?.isActive ?? false;

  @override
  DateTime get value => _currentUtc ?? _source.nowUtc();

  @override
  void addListener(VoidCallback listener) {
    if (_disposed) {
      throw StateError('Clock ticker has been disposed');
    }

    final wasEmpty = !hasListeners;

    super.addListener(listener);

    if (!wasEmpty) return;

    final binding = WidgetsBinding.instance;

    _binding = binding;

    final lifecycle = binding.lifecycleState;

    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;

    binding.addObserver(this);

    _currentUtc = _source.nowUtc();

    _startTimer();
  }

  @override
  void removeListener(VoidCallback listener) {
    if (_disposed) return;

    super.removeListener(listener);

    if (hasListeners) return;

    _stopTimer();

    _binding?.removeObserver(this);
    _binding = null;
    _foreground = false;
  }

  void _startTimer() {
    if (_disposed || !_foreground || !hasListeners || isRunning) {
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _refresh() {
    if (_disposed || !_foreground || !hasListeners) {
      return;
    }

    final next = _source.nowUtc();

    if (_currentUtc == next) return;

    _currentUtc = next;

    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed || !hasListeners) return;

    final foreground = state == AppLifecycleState.resumed;

    if (_foreground == foreground) return;

    _foreground = foreground;

    if (!foreground) {
      _stopTimer();
      return;
    }

    _refresh();
    _startTimer();
  }

  @override
  void dispose() {
    if (_disposed) return;

    _disposed = true;

    _stopTimer();

    _binding?.removeObserver(this);
    _binding = null;
    _foreground = false;

    super.dispose();
  }
}
