import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_workspace_screen.dart';

void main() {
  const enabled = bool.fromEnvironment(
    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
    defaultValue: false,
  );

  final clock = find.byKey(const ValueKey('clock.container')).hitTestable();

  final toggle = find.byKey(const ValueKey('clock.zoom.toggle')).hitTestable();

  final host = find.byKey(const ValueKey('admin.workspace.clock.host'));

  final selector = find
      .byKey(const ValueKey('clock.switchCountry'))
      .hitTestable();

  final disclosure = find.byKey(const ValueKey('admin.preview.disclosure'));

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;

    addTearDown(tester.view.resetDevicePixelRatio);

    addTearDown(tester.view.resetPhysicalSize);
  }

  Widget fixture({double scale = 1, bool reducedMotion = false}) {
    return MaterialApp(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reducedMotion,
          ),
          child: child!,
        );
      },
      home: const AdminWorkspaceScreen(),
    );
  }

  Future<void> finish(WidgetTester tester) async {
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pump();

    expect(tester.takeException(), isNull);
  }

  Future<void> tapClock(WidgetTester tester) async {
    expect(clock, findsOneWidget);

    final rect = tester.getRect(clock);

    await tester.tapAt(Offset(rect.left + rect.width * 0.24, rect.center.dy));

    await tester.pumpAndSettle();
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
      testWidgets('Anchored 150 percent zoom $size scale $scale', (
        tester,
      ) async {
        viewport(tester, size);

        await tester.pumpWidget(fixture(scale: scale));

        await tester.pumpAndSettle();

        if (!enabled) {
          expect(host, findsNothing);
          expect(toggle, findsNothing);

          await finish(tester);
          return;
        }

        expect(clock, findsOneWidget);
        expect(toggle, findsOneWidget);

        final originalBarriers = find.byType(ModalBarrier).evaluate().length;

        final originalDialogs = find.byType(Dialog).evaluate().length;

        final original = tester.getRect(clock);

        final originalHost = tester.getRect(host);

        final originalHeader = tester.getRect(find.byType(AppBar));

        final originalDisclosure = tester.getRect(disclosure);

        expect(original.width, closeTo(156, 0.5));

        await tapClock(tester);

        expect(clock, findsOneWidget);
        expect(toggle, findsOneWidget);

        final magnified = tester.getRect(clock);

        expect(magnified.width, closeTo(234, 0.5));

        expect(magnified.right, closeTo(original.right, 0.5));

        expect(magnified.top, closeTo(original.top, 0.5));

        expect(magnified.left, closeTo(original.left - 78, 0.5));

        expect(magnified.height, greaterThan(original.height));

        expect(magnified.left, greaterThanOrEqualTo(0));

        expect(magnified.right, lessThanOrEqualTo(size.width));

        expect(magnified.bottom, lessThanOrEqualTo(size.height));

        expect(tester.getRect(host), originalHost);

        expect(tester.getRect(find.byType(AppBar)), originalHeader);

        expect(tester.getRect(disclosure), originalDisclosure);

        expect(selector, findsOneWidget);

        expect(find.byType(Dialog).evaluate().length, originalDialogs);

        expect(find.byType(ModalBarrier).evaluate().length, originalBarriers);

        await tapClock(tester);

        expect(clock, findsOneWidget);

        final restored = tester.getRect(clock);

        expect(restored.width, closeTo(original.width, 0.5));

        expect(restored.right, closeTo(original.right, 0.5));

        expect(restored.top, closeTo(original.top, 0.5));

        await finish(tester);
      });
    }
  }

  testWidgets('Repeated magnification cycles do not duplicate overlays', (
    tester,
  ) async {
    viewport(tester, const Size(390, 844));

    await tester.pumpWidget(fixture());

    await tester.pumpAndSettle();

    if (enabled) {
      for (var i = 0; i < 5; i++) {
        await tapClock(tester);

        expect(tester.getRect(clock).width, closeTo(234, 0.5));

        expect(clock, findsOneWidget);

        await tapClock(tester);

        expect(tester.getRect(clock).width, closeTo(156, 0.5));

        expect(clock, findsOneWidget);
      }
    } else {
      expect(clock, findsNothing);
    }

    await finish(tester);
  });

  testWidgets('Magnified country selector remains independently functional', (
    tester,
  ) async {
    viewport(tester, const Size(390, 844));

    await tester.pumpWidget(fixture());

    await tester.pumpAndSettle();

    if (enabled) {
      await tapClock(tester);

      expect(tester.getRect(clock).width, closeTo(234, 0.5));

      await tester.tap(selector);

      await tester.pumpAndSettle();

      final search = find.byKey(const ValueKey('clock.country.search'));

      expect(search, findsOneWidget);

      await tester.enterText(search, 'Riyadh');

      await tester.pumpAndSettle();

      final riyadh = find
          .byKey(const ValueKey('clock.zone.Asia/Riyadh'))
          .hitTestable();

      expect(riyadh, findsOneWidget);

      await tester.tap(riyadh);

      await tester.pumpAndSettle();

      expect(clock, findsOneWidget);

      expect(tester.getRect(clock).width, closeTo(156, 0.5));

      expect(
        find.descendant(of: clock, matching: find.textContaining('Riyadh')),
        findsOneWidget,
      );
    } else {
      expect(selector, findsNothing);
    }

    await finish(tester);
  });

  testWidgets('Reduced motion magnifies without animated delay', (
    tester,
  ) async {
    viewport(tester, const Size(390, 844));

    await tester.pumpWidget(fixture(reducedMotion: true));

    await tester.pumpAndSettle();

    if (enabled) {
      final original = tester.getRect(clock);

      await tester.tapAt(Offset(original.left + 30, original.center.dy));

      await tester.pump();

      expect(tester.getRect(clock).width, closeTo(234, 0.5));

      final magnified = tester.getRect(clock);

      await tester.tapAt(Offset(magnified.left + 30, magnified.center.dy));

      await tester.pump();

      expect(tester.getRect(clock).width, closeTo(156, 0.5));
    } else {
      expect(clock, findsNothing);
    }

    await finish(tester);
  });

  testWidgets('Removing the workspace disposes magnified overlay', (
    tester,
  ) async {
    viewport(tester, const Size(390, 844));

    await tester.pumpWidget(fixture());

    await tester.pumpAndSettle();

    if (enabled) {
      await tapClock(tester);

      expect(tester.getRect(clock).width, closeTo(234, 0.5));
    }

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Replacement workspace'))),
    );

    await tester.pumpAndSettle();

    expect(clock, findsNothing);
    expect(toggle, findsNothing);
    expect(host, findsNothing);

    await finish(tester);
  });
}
