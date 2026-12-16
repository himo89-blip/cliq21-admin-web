import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

abstract final class UniversalClockPalette {
  static const background = Color(0xFF1C1C1C);
  static const foreground = Color(0xFFFFFFFF);
  static const secondHand = Color(0xFFFFB444);
  static const border = Color(0xFF414141);
  static const minorMarker = Color(0xFF717171);
}

/// Pure display geometry. Independent of device timezone,
/// transaction timestamps and business authorization.
abstract final class AnalogClockGeometry {
  static double hourAngle(DateTime time) {
    return (time.hour % 12 + time.minute / 60 + time.second / 3600) *
        math.pi /
        6;
  }

  static double minuteAngle(DateTime time) {
    return (time.minute + time.second / 60) * math.pi / 30;
  }

  static double secondAngle(DateTime time) {
    return time.second * math.pi / 30;
  }

  static Offset point(Offset center, double radius, double angle) {
    return Offset(
      center.dx + radius * math.sin(angle),
      center.dy - radius * math.cos(angle),
    );
  }
}

/// Static clock face. It has no timer subscription.
final class AnalogClockFacePainter extends CustomPainter {
  const AnalogClockFacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2;

    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      radius * .98,
      Paint()..color = UniversalClockPalette.background,
    );

    canvas.drawCircle(
      center,
      radius * .96,
      Paint()
        ..color = UniversalClockPalette.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .018,
    );

    final marker = Paint()..strokeCap = StrokeCap.round;

    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final angle = i * math.pi / 30;

      marker
        ..color = major
            ? UniversalClockPalette.foreground
            : UniversalClockPalette.minorMarker
        ..strokeWidth = radius * (major ? .018 : .008);

      canvas.drawLine(
        AnalogClockGeometry.point(center, radius * (major ? .83 : .89), angle),
        AnalogClockGeometry.point(center, radius * .93, angle),
        marker,
      );
    }

    final text = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    try {
      for (var i = 1; i <= 12; i++) {
        final position = AnalogClockGeometry.point(
          center,
          radius * .68,
          i * math.pi / 6,
        );

        text.text = TextSpan(
          text: '$i',
          style: TextStyle(
            color: UniversalClockPalette.foreground,
            fontSize: radius * .17,
            fontWeight: FontWeight.w500,
          ),
        );

        text.layout();

        text.paint(canvas, position - Offset(text.width / 2, text.height / 2));
      }
    } finally {
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant AnalogClockFacePainter oldDelegate) => false;
}

/// Dynamic layer receives already-resolved display time.
/// Listenable updates request paint, not widget rebuilds.
final class AnalogClockHandsPainter extends CustomPainter {
  AnalogClockHandsPainter({
    required this.time,
    this.color = UniversalClockPalette.foreground,
    this.secondsColor = UniversalClockPalette.secondHand,
  }) : super(repaint: time);

  final ValueListenable<DateTime> time;
  final Color color;
  final Color secondsColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2;

    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    final current = time.value;

    void hand(
      double angle,
      double length,
      double width,
      Color handColor, {
      double tail = 0,
    }) {
      canvas.drawLine(
        AnalogClockGeometry.point(center, radius * tail, angle + math.pi),
        AnalogClockGeometry.point(center, radius * length, angle),
        Paint()
          ..color = handColor
          ..strokeWidth = radius * width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(AnalogClockGeometry.hourAngle(current), .43, .058, color);

    hand(AnalogClockGeometry.minuteAngle(current), .64, .037, color);

    hand(
      AnalogClockGeometry.secondAngle(current),
      .88,
      .019,
      secondsColor,
      tail: .15,
    );

    canvas.drawCircle(center, radius * .042, Paint()..color = secondsColor);
  }

  @override
  bool shouldRepaint(covariant AnalogClockHandsPainter oldDelegate) {
    return !identical(oldDelegate.time, time) ||
        oldDelegate.color != color ||
        oldDelegate.secondsColor != secondsColor;
  }
}
