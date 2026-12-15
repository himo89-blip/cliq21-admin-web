import 'package:flutter/material.dart';

enum AdminDisplayClass {
  mobile,
  tablet,
  compactLaptop,
  desktop,
  wideDesktop,
  ultraWide,
}

@immutable
class AdminAdaptiveDisplay {
  const AdminAdaptiveDisplay({
    required this.width,
    required this.height,
    required this.textScale,
  });

  final double width;
  final double height;
  final double textScale;

  factory AdminAdaptiveDisplay.of(BuildContext context) {
    final media = MediaQuery.of(context);

    return AdminAdaptiveDisplay(
      width: media.size.width,
      height: media.size.height,
      textScale: media.textScaler.scale(1),
    );
  }

  AdminDisplayClass get displayClass {
    if (width < 600) {
      return AdminDisplayClass.mobile;
    }

    if (width < 1024) {
      return AdminDisplayClass.tablet;
    }

    if (width < 1440) {
      return AdminDisplayClass.compactLaptop;
    }

    if (width < 1920) {
      return AdminDisplayClass.desktop;
    }

    if (width < 2560) {
      return AdminDisplayClass.wideDesktop;
    }

    return AdminDisplayClass.ultraWide;
  }

  bool get largeDisplay => width >= 1920 && height >= 900;

  bool get permanentSidebar => width >= 960 && textScale <= 1.3;

  double get sidebarWidth {
    if (width >= 2560) return 280;
    if (width >= 1920) return 250;
    if (width >= 1440) return 224;

    return 200;
  }

  double get pagePadding {
    if (width >= 2560) return 28;
    if (width >= 1920) return 24;
    if (width >= 1024) return 16;
    if (width >= 600) return 14;

    return 12;
  }

  double get sectionGap {
    if (width >= 2560) return 24;
    if (width >= 1920) return 20;
    if (width >= 1024) return 12;

    return 10;
  }

  double get headingSize {
    if (width >= 2560) return 34;
    if (width >= 1920) return 30;
    if (width >= 1024) return 26;

    return 22;
  }

  double get metricValueSize {
    if (width >= 2560) return 40;
    if (width >= 1920) return 34;
    if (width >= 1024) return 26;

    return 24;
  }

  double get dashboardMapHeight {
    if (width >= 2560 && height >= 1440) {
      return (height * 0.32).clamp(360.0, 720.0).toDouble();
    }

    if (width >= 1920) return 340;
    if (width >= 1440) return 280;
    if (width >= 1024) return 240;

    return 220;
  }

  int metricColumns(double availableWidth) {
    if (textScale > 1.3) return 1;
    if (availableWidth >= 760) return 5;
    if (availableWidth >= 540) return 3;
    if (availableWidth >= 380) return 2;

    return 1;
  }

  bool useMultiColumnPanels(double availableWidth) {
    return availableWidth >= 820 && textScale <= 1.3;
  }

  double metricWidth(double availableWidth) {
    final columns = metricColumns(availableWidth);

    return ((availableWidth - (columns - 1) * sectionGap) / columns)
        .clamp(0.0, double.infinity)
        .toDouble();
  }
}
