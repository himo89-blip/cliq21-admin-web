import 'dart:math' as math;

import 'package:flutter/material.dart';

abstract final class RoyalJadeDesign {
  static const royalGreen = Color(0xFF065638);
  static const softJade = Color(0xFF2E8B68);
  static const frostedMint = Color(0xFFD4EBDE);
  static const mintPearl = Color(0xFFF4F9F6);
  static const pearlWhite = Color(0xFFFFFFFF);
  static const signatureGold = Color(0xFFD4AF37);
  static const softYellow = Color(0xFFF7D66B);
  static const forestText = Color(0xFF193C30);

  static const radius = 16.0;
  static const spacing = 16.0;

  static const transitionDuration = Duration(milliseconds: 200);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalGreen, softJade],
  );

  static const workspaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [frostedMint, mintPearl, pearlWhite],
  );

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: royalGreen,
        primary: royalGreen,
        secondary: softJade,
        surface: pearlWhite,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: frostedMint,
      appBarTheme: const AppBarTheme(
        backgroundColor: royalGreen,
        foregroundColor: pearlWhite,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: royalGreen,
          foregroundColor: pearlWhite,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pearlWhite,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerColor: frostedMint,
    );
  }
}

class RoyalJadeArtwork extends StatelessWidget {
  const RoyalJadeArtwork({super.key, this.isHeader = false});

  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: isHeader
                  ? RoyalJadeDesign.headerGradient
                  : RoyalJadeDesign.workspaceGradient,
            ),
            child: CustomPaint(
              painter: RoyalJadeGlobePainter(isHeader: isHeader),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class RoyalJadeGlobePainter extends CustomPainter {
  const RoyalJadeGlobePainter({required this.isHeader});

  final bool isHeader;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final width = size.width;
    final height = size.height;

    final radius = math.min(width * 0.42, height * 0.68);

    final center = Offset(width * 0.08, height * 0.90);

    final globeBounds = Rect.fromCircle(center: center, radius: radius);

    final globePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          RoyalJadeDesign.pearlWhite.withValues(alpha: isHeader ? 0.18 : 0.70),
          RoyalJadeDesign.softJade.withValues(alpha: 0.12),
        ],
      ).createShader(globeBounds);

    canvas.drawCircle(center, radius, globePaint);

    canvas.save();

    canvas.clipPath(Path()..addOval(globeBounds));

    _paintContinents(canvas, globeBounds);
    _paintNetwork(canvas, globeBounds);

    final gridPaint = Paint()
      ..color =
          (isHeader ? RoyalJadeDesign.pearlWhite : RoyalJadeDesign.softJade)
              .withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (final ratio in [0.25, 0.50, 0.75, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2 * ratio,
          height: radius * 2,
        ),
        gridPaint,
      );
    }

    for (var i = -3; i <= 3; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + radius * i * 0.23),
          width: radius * 2,
          height: radius * 0.32,
        ),
        gridPaint,
      );
    }

    canvas.restore();

    final ringPaint = Paint()
      ..color = RoyalJadeDesign.signatureGold.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, radius, ringPaint);

    final colors = [
      RoyalJadeDesign.softJade,
      RoyalJadeDesign.signatureGold,
      RoyalJadeDesign.softYellow,
    ];

    for (var i = 0; i < colors.length; i++) {
      final shift = i * height * 0.07;

      final curve = Path()
        ..moveTo(-10, height * 0.75 + shift)
        ..cubicTo(
          width * 0.16,
          height * 0.48 + shift,
          width * 0.25,
          height * 0.85 + shift,
          width * 0.48,
          -height * 0.12 + shift,
        );

      canvas.drawPath(
        curve,
        Paint()
          ..color = colors[i].withValues(alpha: isHeader ? 0.72 : 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 1 ? 2.0 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    final orbCenter = Offset(width * 0.28, height * 0.22);

    final orbRadius = radius * 0.12;

    canvas.drawCircle(
      orbCenter,
      orbRadius,
      Paint()..color = RoyalJadeDesign.softYellow.withValues(alpha: 0.14),
    );

    canvas.restore();
  }

  void _paintContinents(Canvas canvas, Rect bounds) {
    const continents = <List<Offset>>[
      [
        Offset(0.08, 0.20),
        Offset(0.19, 0.12),
        Offset(0.31, 0.14),
        Offset(0.40, 0.23),
        Offset(0.35, 0.30),
        Offset(0.25, 0.32),
        Offset(0.22, 0.40),
        Offset(0.29, 0.47),
        Offset(0.25, 0.51),
        Offset(0.15, 0.43),
        Offset(0.09, 0.33),
      ],
      [
        Offset(0.28, 0.51),
        Offset(0.39, 0.55),
        Offset(0.43, 0.65),
        Offset(0.38, 0.76),
        Offset(0.32, 0.89),
        Offset(0.27, 0.82),
        Offset(0.24, 0.65),
      ],
      [
        Offset(0.47, 0.24),
        Offset(0.55, 0.16),
        Offset(0.66, 0.18),
        Offset(0.78, 0.13),
        Offset(0.92, 0.24),
        Offset(0.94, 0.34),
        Offset(0.82, 0.43),
        Offset(0.74, 0.36),
        Offset(0.70, 0.45),
        Offset(0.62, 0.36),
        Offset(0.52, 0.33),
      ],
      [
        Offset(0.48, 0.37),
        Offset(0.59, 0.36),
        Offset(0.66, 0.46),
        Offset(0.62, 0.60),
        Offset(0.55, 0.70),
        Offset(0.49, 0.60),
        Offset(0.44, 0.46),
      ],
      [
        Offset(0.77, 0.66),
        Offset(0.88, 0.63),
        Offset(0.94, 0.73),
        Offset(0.86, 0.80),
        Offset(0.75, 0.75),
      ],
    ];

    final paint = Paint()
      ..color =
          (isHeader ? RoyalJadeDesign.pearlWhite : RoyalJadeDesign.softJade)
              .withValues(alpha: isHeader ? 0.14 : 0.17)
      ..style = PaintingStyle.fill;

    for (final continent in continents) {
      final path = Path();

      for (var i = 0; i < continent.length; i++) {
        final point = continent[i];

        final x = bounds.left + point.dx * bounds.width;

        final y = bounds.top + point.dy * bounds.height;

        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      path.close();

      canvas.drawPath(path, paint);
    }
  }

  void _paintNetwork(Canvas canvas, Rect bounds) {
    const points = [
      Offset(0.23, 0.28),
      Offset(0.34, 0.65),
      Offset(0.54, 0.28),
      Offset(0.57, 0.53),
      Offset(0.83, 0.31),
      Offset(0.85, 0.72),
    ];

    Offset project(Offset point) => Offset(
      bounds.left + point.dx * bounds.width,
      bounds.top + point.dy * bounds.height,
    );

    const links = [(0, 2), (0, 1), (2, 3), (2, 4), (3, 5), (4, 5)];

    final line = Paint()
      ..color = RoyalJadeDesign.signatureGold.withValues(alpha: 0.40)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    for (final link in links) {
      final a = project(points[link.$1]);
      final b = project(points[link.$2]);

      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(
          (a.dx + b.dx) / 2,
          (a.dy + b.dy) / 2 - bounds.height * 0.10,
          b.dx,
          b.dy,
        );

      canvas.drawPath(path, line);
    }

    for (final point in points) {
      final center = project(point);

      final radius = math.max(1.2, bounds.width * 0.009);

      canvas.drawCircle(
        center,
        radius * 2.8,
        Paint()..color = RoyalJadeDesign.softYellow.withValues(alpha: 0.13),
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()..color = RoyalJadeDesign.signatureGold.withValues(alpha: 0.65),
      );
    }
  }

  @override
  bool shouldRepaint(covariant RoyalJadeGlobePainter oldDelegate) {
    return oldDelegate.isHeader != isHeader;
  }
}
