import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/core/universal_clock/country_selectable_clock.dart';
import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_workspace_screen.dart';

void main() {
  const enabled = bool.fromEnvironment(
    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
    defaultValue: false,
  );

  const modules = [
    'Home Dashboard',
    'Customers',
    'Merchants',
    'Orders',
    'Riders',
    'Fleet',
    'Warehouse',
    'Dispatch',
    'Finance',
    'Security',
    'Settings',
    'Live Operations',
    'Regional Operations',
    'Suppliers',
    'Products',
    'Membership',
    'Rewards',
    'Customer Support',
    'Cargo & Parcel',
    'B2B Enterprise',
    'Asset Custody',
    'Payments & COD',
    'Settlements',
    'Analytics',
  ];

  final clock = find.byKey(const ValueKey('admin.preview.clock'));

  Widget fixture(double scale) {
    return MaterialApp(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        );
      },
      home: const AdminWorkspaceScreen(),
    );
  }

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;

    addTearDown(tester.view.resetDevicePixelRatio);

    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> navigate(
    WidgetTester tester,
    int index, {
    required bool desktop,
  }) async {
    if (!desktop) {
      final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold).first);

      scaffold.openDrawer();

      await tester.pumpAndSettle();
    }

    final target = find.byKey(ValueKey('admin.nav.$index'));

    final navigationList = desktop
        ? find.byType(ListView).first
        : find
              .descendant(
                of: find.byType(Drawer),
                matching: find.byType(ListView),
              )
              .first;

    expect(navigationList, findsOneWidget);

    final scrollable = find
        .descendant(of: navigationList, matching: find.byType(Scrollable))
        .first;

    expect(scrollable, findsOneWidget);

    // Build lazy navigation items when required.
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        180,
        scrollable: scrollable,
        maxScrolls: 50,
      );

      await tester.pumpAndSettle();
    }

    expect(target, findsOneWidget);

    // Center the item within its actual scroll viewport.
    await Scrollable.ensureVisible(
      tester.element(target),
      alignment: 0.5,
      duration: Duration.zero,
    );

    await tester.pumpAndSettle();

    // Handle partially visible cached list children.
    for (
      var attempt = 0;
      attempt < 12 && target.hitTestable().evaluate().isEmpty;
      attempt++
    ) {
      final itemRect = tester.getRect(target);
      final viewportRect = tester.getRect(scrollable);

      final delta = itemRect.center.dy > viewportRect.center.dy
          ? -120.0
          : 120.0;

      await tester.drag(scrollable, Offset(0, delta));

      await tester.pumpAndSettle();
    }

    expect(
      target.hitTestable(),
      findsOneWidget,
      reason: 'Navigation item $index must be clickable',
    );

    await tester.tap(target.hitTestable());

    await tester.pumpAndSettle();
  }

  void verify(WidgetTester tester, int index) {
    expect(
      find.byKey(const ValueKey('admin.preview.disclosure')),
      findsOneWidget,
    );

    expect(
      find.text(
        'DEVELOPER PREVIEW — No live data. '
        'Production access and operational mutations are disabled.',
      ),
      findsOneWidget,
    );

    if (index != 0) {
      expect(find.byKey(ValueKey('admin.panel.$index')), findsOneWidget);
    }

    expect(clock, enabled ? findsOneWidget : findsNothing);

    if (enabled) {
      final widget = tester.widget<CountrySelectableClock>(clock);

      expect(widget.defaultOption.zone, 'Asia/Manila');

      expect(widget.allowSwitch, isTrue);

      expect(find.byKey(const ValueKey('clock.digital')), findsOneWidget);
    }

    expect(tester.takeException(), isNull, reason: 'Module ${modules[index]}');
  }

  for (final environment in [
    ('Desktop', const Size(1440, 900), 1.0, true),
    ('Mobile', const Size(390, 844), 1.3, false),
  ]) {
    for (var index = 0; index < modules.length; index++) {
      testWidgets('${environment.$1}: ${modules[index]}', (tester) async {
        viewport(tester, environment.$2);

        await tester.pumpWidget(fixture(environment.$3));

        await tester.pumpAndSettle();

        final initialState = enabled ? tester.state(clock) : null;

        if (index != 0) {
          await navigate(tester, index, desktop: environment.$4);
        }

        verify(tester, index);

        if (enabled) {
          expect(tester.state(clock), same(initialState));
        }

        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
