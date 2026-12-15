import 'package:flutter/material.dart';

import 'royal_jade_design.dart';

abstract final class RoyalJadeV3 {
  static const royalGreen = Color(0xFF065638);
  static const deepRoyal = Color(0xFF034B36);
  static const softJade = Color(0xFF2E8B68);
  static const mintBackground = Color(0xFFBCE4D0);
  static const mintLight = Color(0xFFDAF2E5);
  static const mintSurface = Color(0xFFEDF8F0);
  static const signatureGold = Color(0xFFD4AF37);
  static const softYellow = Color(0xFFF7D66B);
  static const forestText = Color(0xFF193C30);
  static const mutedText = Color(0xFF526D60);
  static const mintBorder = Color(0xFFB5DCC7);

  static const cardRadius = 14.0;
  static const spacing = 16.0;

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mintLight, mintBackground, Color(0xFFC8E9D8)],
  );

  static const surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0FAF4), mintLight],
  );

  static const navigationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalGreen, deepRoyal],
  );

  static const goldGradient = LinearGradient(
    colors: [Color(0xFFFBE49A), softYellow, signatureGold],
  );

  static BoxDecoration panel({bool emphasized = false}) {
    return BoxDecoration(
      gradient: emphasized ? navigationGradient : surfaceGradient,
      borderRadius: BorderRadius.circular(cardRadius),
      border: Border.all(color: emphasized ? signatureGold : mintBorder),
      boxShadow: [
        BoxShadow(
          color: royalGreen.withValues(alpha: 0.09),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static ThemeData theme() {
    final base = RoyalJadeDesign.lightTheme();

    return base.copyWith(
      scaffoldBackgroundColor: mintBackground,
      colorScheme: base.colorScheme.copyWith(
        primary: royalGreen,
        secondary: softJade,
        surface: mintSurface,
        onSurface: forestText,
      ),
      dividerColor: mintBorder,
    );
  }
}
