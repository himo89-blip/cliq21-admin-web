import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'analog_clock_painter.dart';
import 'clock_feature_flags.dart';
import 'clock_timezone_resolver.dart';
import 'shared_clock_ticker.dart';

/// Display-only adaptive clock.
///
/// Personal display timezone selection must never modify
/// operational authority, transaction country, currency,
/// pricing, dispatch or server-authoritative timestamps.
final class UniversalLiveClock extends StatefulWidget {
  const UniversalLiveClock({
    super.key,
    required this.zoneIdentifier,
    required this.countryLabel,
    this.enabled = ClockFeatureFlags.enabled,
    this.visible = true,
    this.use24HourFormat = false,
    this.compactHeader = false,
    this.onSwitchCountry,
    this.ticker,
  });

  final String? zoneIdentifier;
  final String countryLabel;

  final bool enabled;
  final bool visible;
  final bool use24HourFormat;
  final bool compactHeader;

  /// Optional presentation-only country selection callback.
  final VoidCallback? onSwitchCountry;

  /// Optional injected ticker for deterministic testing.
  final SharedClockTicker? ticker;

  @override
  State<UniversalLiveClock> createState() => _UniversalLiveClockState();
}

final class _UniversalLiveClockState extends State<UniversalLiveClock>
    with SingleTickerProviderStateMixin {
  final _displayTime = ValueNotifier<DateTime>(DateTime.utc(1970));

  final _digitalTime = ValueNotifier<String>('--:--');

  SharedClockTicker? _activeTicker;

  bool _tickerAllowed = false;
  bool _zoneAvailable = false;

  final LayerLink _zoomAnchor = LayerLink();

  final OverlayPortalController _zoomPortal = OverlayPortalController();

  late final AnimationController _zoomAnimation;

  bool _magnified = false;

  @override
  void initState() {
    super.initState();

    _zoomAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _zoomAnimation.addStatusListener(_handleZoomStatus);
  }

  void _handleZoomStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        !_magnified &&
        _zoomPortal.isShowing &&
        mounted) {
      _zoomPortal.hide();
      setState(() {});
    }
  }

  void _toggleMagnification() {
    if (!widget.enabled ||
        !widget.visible ||
        !widget.compactHeader ||
        !_zoneAvailable) {
      return;
    }

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (_magnified) {
      setState(() => _magnified = false);

      if (reduceMotion) {
        _zoomAnimation.value = 0;
        if (_zoomPortal.isShowing) {
          _zoomPortal.hide();
        }
      } else {
        _zoomAnimation.reverse();
      }

      return;
    }

    setState(() => _magnified = true);

    if (!_zoomPortal.isShowing) {
      _zoomPortal.show();
    }

    if (reduceMotion) {
      _zoomAnimation.value = 1;
    } else {
      _zoomAnimation.forward();
    }
  }

  void _resetMagnification() {
    _magnified = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _zoomAnimation.value = 0;

      if (_zoomPortal.isShowing) {
        _zoomPortal.hide();
        setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _tickerAllowed =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);

    _synchronizeSubscription();
  }

  @override
  void didUpdateWidget(covariant UniversalLiveClock oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.enabled ||
        !widget.visible ||
        !widget.compactHeader ||
        oldWidget.zoneIdentifier != widget.zoneIdentifier) {
      _resetMagnification();
    }

    _synchronizeSubscription();
  }

  bool get _shouldSubscribe =>
      widget.enabled && widget.visible && _tickerAllowed;

  void _unsubscribe() {
    _activeTicker?.removeListener(_refresh);
    _activeTicker = null;
  }

  void _synchronizeSubscription() {
    if (!_shouldSubscribe) {
      _unsubscribe();
      return;
    }

    _zoneAvailable =
        ClockTimezoneResolver.resolve(widget.zoneIdentifier) != null;

    if (!_zoneAvailable) {
      _unsubscribe();
      _digitalTime.value = '--:--';
      return;
    }

    final desired = widget.ticker ?? SharedClockTicker.shared;

    if (!identical(_activeTicker, desired)) {
      _unsubscribe();

      _activeTicker = desired;
      desired.addListener(_refresh);
    }

    _refresh();
  }

  String _formatDigital(DateTime time) {
    final minute = time.minute.toString().padLeft(2, '0');

    if (widget.use24HourFormat) {
      final hour = time.hour.toString().padLeft(2, '0');

      return '$hour:$minute';
    }

    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;

    final suffix = time.hour < 12 ? 'AM' : 'PM';

    return '$hour:$minute $suffix';
  }

  void _refresh() {
    final ticker = _activeTicker;

    if (ticker == null) return;

    final local = ClockTimezoneResolver.convert(
      ticker.value,
      widget.zoneIdentifier,
    );

    if (local == null) return;

    // Compare visible components rather than epoch alone.
    // Timezone switching can preserve the same UTC instant
    // while changing the displayed clock hands.
    final previous = _displayTime.value;

    if (previous.hour != local.hour ||
        previous.minute != local.minute ||
        previous.second != local.second) {
      _displayTime.value = DateTime.utc(
        1970,
        1,
        1,
        local.hour,
        local.minute,
        local.second,
      );
    }

    final formatted = _formatDigital(local);

    if (_digitalTime.value != formatted) {
      _digitalTime.value = formatted;
    }
  }

  @override
  void dispose() {
    _zoomAnimation.removeStatusListener(_handleZoomStatus);

    _zoomAnimation.dispose();

    _unsubscribe();
    _displayTime.dispose();
    _digitalTime.dispose();

    super.dispose();
  }

  Widget _countrySwitch({double scale = 1}) {
    final callback = widget.onSwitchCountry;

    if (callback == null) {
      return const SizedBox.shrink();
    }

    if (widget.compactHeader) {
      return IconButton(
        key: const ValueKey('clock.switchCountry'),
        tooltip: 'Switch Country',
        onPressed: callback,
        icon: Icon(
          Icons.public,
          color: UniversalClockPalette.secondHand,
          size: 18 * scale,
        ),
        constraints: BoxConstraints(
          minWidth: 44 * scale,
          minHeight: 44 * scale,
        ),
        padding: EdgeInsets.zero,
      );
    }

    return TextButton(
      key: const ValueKey('clock.switchCountry'),
      onPressed: callback,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: const Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 3,
        children: [
          Icon(Icons.public, color: UniversalClockPalette.secondHand, size: 12),
          Text('Switch Country', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _digitalPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<String>(
          valueListenable: _digitalTime,
          builder: (context, time, child) {
            return Semantics(
              label: '${widget.countryLabel} time: $time',
              excludeSemantics: true,
              child: Text(
                time,
                key: const ValueKey('clock.digital'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          },
        ),
        Text(
          widget.countryLabel,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        _countrySwitch(),
      ],
    );
  }

  Widget _compactClock({double scale = 1}) {
    return Container(
      key: const ValueKey('clock.container'),
      width: 156 * scale,
      padding: EdgeInsets.symmetric(horizontal: 5 * scale, vertical: 2 * scale),
      decoration: BoxDecoration(
        color: UniversalClockPalette.background,
        borderRadius: BorderRadius.circular(8 * scale),
        border: Border.all(color: UniversalClockPalette.border),
        boxShadow: scale > 1
            ? const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('clock.zoom.toggle'),
          borderRadius: BorderRadius.circular(8 * scale),
          onTap: _toggleMagnification,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_zoneAvailable)
                _analog(36 * scale)
              else
                SizedBox.square(
                  dimension: 36 * scale,
                  child: Icon(
                    Icons.schedule,
                    color: Colors.white70,
                    size: 22 * scale,
                  ),
                ),
              SizedBox(width: 4 * scale),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ValueListenableBuilder<String>(
                      valueListenable: _digitalTime,
                      builder: (context, time, child) {
                        return Semantics(
                          label: '${widget.countryLabel} time: $time',
                          excludeSemantics: true,
                          child: Text(
                            time,
                            key: const ValueKey('clock.digital'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
                    Text(
                      widget.countryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9 * scale,
                      ),
                    ),
                  ],
                ),
              ),
              _countrySwitch(scale: scale),
            ],
          ),
        ),
      ),
    );
  }

  Widget _anchoredCompactClock() {
    return OverlayPortal(
      controller: _zoomPortal,

      overlayChildBuilder: (context) {
        if (!widget.enabled || !widget.visible || !widget.compactHeader) {
          return const SizedBox.shrink();
        }

        return SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CompositedTransformFollower(
                link: _zoomAnchor,
                showWhenUnlinked: false,
                targetAnchor: Alignment.topRight,
                followerAnchor: Alignment.topRight,
                child: AnimatedBuilder(
                  animation: _zoomAnimation,
                  builder: (context, child) {
                    final curve = Curves.easeInOut.transform(
                      _zoomAnimation.value,
                    );

                    final requestedScale = 1.0 + 0.5 * curve;

                    final availableWidth = MediaQuery.sizeOf(context).width - 8;

                    final effectiveScale = math.min(
                      requestedScale,
                      math.max(1.0, availableWidth / 156),
                    );

                    return Semantics(
                      label: 'Magnified live clock',
                      child: _compactClock(scale: effectiveScale),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },

      child: CompositedTransformTarget(
        link: _zoomAnchor,
        child: Semantics(
          label: 'Live clock, tap to enlarge',
          child: SizedBox(
            width: 156,
            child: Visibility(
              visible: !_zoomPortal.isShowing,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: _compactClock(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _analog(double dimension) {
    return SizedBox.square(
      dimension: dimension,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: CustomPaint(painter: AnalogClockFacePainter()),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: AnalogClockHandsPainter(time: _displayTime),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || !widget.visible) {
      return const SizedBox.shrink();
    }

    if (widget.compactHeader) {
      return _anchoredCompactClock();
    }

    return Container(
      key: const ValueKey('clock.container'),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: UniversalClockPalette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: UniversalClockPalette.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 220.0;

          if (!_zoneAvailable) {
            return SizedBox(
              width: math.min(width, 220.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Time zone unavailable',
                    key: ValueKey('clock.unavailable'),
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  _countrySwitch(),
                ],
              ),
            );
          }

          final scale = MediaQuery.textScalerOf(context).scale(1);

          final horizontal = width >= 190 && scale <= 1.3;

          if (horizontal) {
            return SizedBox(
              width: math.min(width, 240.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _analog(64),
                  const SizedBox(width: 8),
                  Expanded(child: _digitalPanel()),
                ],
              ),
            );
          }

          return SizedBox(
            width: math.min(width, 180.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _analog(math.min(width, 56.0)),
                const SizedBox(height: 4),
                _digitalPanel(),
              ],
            ),
          );
        },
      ),
    );
  }
}
