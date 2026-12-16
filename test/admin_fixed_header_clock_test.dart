import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/core/universal_clock/universal_live_clock.dart';
import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_workspace_screen.dart';

void main() {
  const enabled = bool.fromEnvironment(
    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
    defaultValue: false,
  );

  final host = find.byKey(const ValueKey('admin.workspace.clock.host'));

  final digital = find.byKey(const ValueKey('clock.digital'));

  final selector = find.byKey(const ValueKey('clock.switchCountry'));

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;

    addTearDown(tester.view.resetDevicePixelRatio);

    addTearDown(tester.view.resetPhysicalSize);
  }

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

  Future<void> finish(WidgetTester tester) async {
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  }

  for (final size in [
    const Size(320, 568),
    const Size(360, 800),
    const Size(390, 844),
    const Size(844, 390),
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(1440, 900),
    const Size(1920, 1080),
  ]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('Fixed top-right clock $size scale $scale', (tester) async {
        viewport(tester, size);

        await tester.pumpWidget(fixture(scale));

        await tester.pumpAndSettle();

        expect(host, enabled ? findsOneWidget : findsNothing);

        if (enabled) {
          expect(
            find.descendant(of: find.byType(AppBar), matching: host),
            findsOneWidget,
          );

          final headerRect = tester.getRect(find.byType(AppBar));

          final clockRect = tester.getRect(host);

          expect(headerRect.contains(clockRect.topLeft), isTrue);

          expect(clockRect.bottom, lessThanOrEqualTo(headerRect.bottom));

          expect(size.width - clockRect.right, inInclusiveRange(0.0, 12.0));

          expect(clockRect.width, lessThanOrEqualTo(156.0));

          expect(digital, findsOneWidget);

          expect(selector.hitTestable(), findsOneWidget);

          final selectorRect = tester.getRect(selector);

          expect(selectorRect.width, greaterThanOrEqualTo(44));

          expect(selectorRect.height, greaterThanOrEqualTo(44));

          final widget = tester.widget<UniversalLiveClock>(
            find.descendant(
              of: host,
              matching: find.byType(UniversalLiveClock),
            ),
          );

          expect(widget.compactHeader, isTrue);

          expect(find.byKey(const ValueKey('clock.container')), findsOneWidget);
        }

        await finish(tester);
      });
    }
  }

  for (final size in [const Size(390, 844), const Size(1440, 900)]) {
    testWidgets('Clock remains fixed during scrolling $size', (tester) async {
      viewport(tester, size);

      await tester.pumpWidget(fixture(1.0));

      await tester.pumpAndSettle();

      final page = find.byKey(const ValueKey('admin.workspace.page'));

      final scrollable = find
          .descendant(of: page, matching: find.byType(Scrollable))
          .first;

      final state = tester.state<ScrollableState>(scrollable);

      final initialOffset = state.position.pixels;

      final initialClock = enabled ? tester.getRect(host) : null;

      await tester.drag(page, const Offset(0, -500));

      await tester.pumpAndSettle();

      expect(state.position.pixels, greaterThan(initialOffset));

      if (enabled) {
        expect(tester.getRect(host), initialClock);

        expect(selector.hitTestable(), findsOneWidget);
      } else {
        expect(host, findsNothing);
      }

      await finish(tester);
    });
  }

  testWidgets('Compact country selector remains operational', (tester) async {
    viewport(tester, const Size(1440, 900));

    await tester.pumpWidget(fixture(1.0));

    await tester.pumpAndSettle();

    if (enabled) {
      await tester.tap(selector);

      await tester.pumpAndSettle();

      final search = find.byKey(const ValueKey('clock.country.search'));

      expect(search, findsOneWidget);

      await tester.enterText(search, 'Riyadh');

      await tester.pumpAndSettle();

      final riyadh = find.byKey(const ValueKey('clock.zone.Asia/Riyadh'));

      expect(riyadh.hitTestable(), findsOneWidget);

      await tester.tap(riyadh);

      await tester.pumpAndSettle();

      final clock = tester.widget<UniversalLiveClock>(
        find.descendant(of: host, matching: find.byType(UniversalLiveClock)),
      );

      expect(clock.zoneIdentifier, 'Asia/Riyadh');

      expect(clock.compactHeader, isTrue);

      expect(host, findsOneWidget);
    } else {
      expect(host, findsNothing);
      expect(selector, findsNothing);
    }

    await finish(tester);
  });
}
