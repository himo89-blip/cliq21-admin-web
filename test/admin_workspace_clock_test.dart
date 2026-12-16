import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/core/universal_clock/country_selectable_clock.dart';
import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_workspace_screen.dart';

void main() {
  const enabled = bool.fromEnvironment(
    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
    defaultValue: false,
  );

  final clock = find.byKey(const ValueKey('admin.preview.clock'));

  Widget fixture({double scale = 1}) {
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

  Future<void> finish(WidgetTester tester) async {
    final error = tester.takeException();

    if (error != null) {
      debugPrint('===== RENDER TREE DIAGNOSTIC =====');
      debugDumpRenderTree();
      debugPrint('===== END RENDER TREE =====');
    }

    expect(error, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  }

  testWidgets('Admin dashboard obeys preview clock activation', (tester) async {
    viewport(tester, const Size(1440, 900));

    await tester.pumpWidget(fixture());
    await tester.pump();

    expect(
      find.byKey(const ValueKey('admin.preview.disclosure')),
      findsOneWidget,
    );

    expect(clock, enabled ? findsOneWidget : findsNothing);

    if (enabled) {
      final widget = tester.widget<CountrySelectableClock>(clock);

      expect(widget.defaultOption.zone, 'Asia/Manila');

      expect(widget.allowSwitch, isTrue);
    }

    await finish(tester);
  });

  for (final size in [
    const Size(390, 844),
    const Size(768, 1024),
    const Size(1280, 800),
    const Size(1440, 900),
    const Size(1920, 1080),
  ]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('Admin clock layout $size scale $scale', (tester) async {
        viewport(tester, size);

        await tester.pumpWidget(fixture(scale: scale));

        await tester.pump();

        expect(clock, enabled ? findsOneWidget : findsNothing);

        if (enabled) {
          final rect = tester.getRect(clock);

          expect(rect.width, greaterThan(0));
          expect(rect.height, greaterThan(0));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(size.width));
          expect(rect.bottom, lessThanOrEqualTo(size.height));
        }

        await finish(tester);
      });
    }
  }

  testWidgets('Clock retained during desktop module navigation', (
    tester,
  ) async {
    viewport(tester, const Size(1440, 900));

    await tester.pumpWidget(fixture());
    await tester.pump();

    final initialState = enabled ? tester.state(clock) : null;

    for (final module in [1, 2, 3, 4, 5, 6, 7]) {
      final target = find.byKey(ValueKey('admin.nav.$module'));

      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();

      expect(clock, enabled ? findsOneWidget : findsNothing);

      if (enabled) {
        expect(tester.state(clock), same(initialState));
      }

      expect(
        find.byKey(const ValueKey('admin.preview.disclosure')),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    }

    await finish(tester);
  });
}
