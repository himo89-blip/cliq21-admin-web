import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_map_fullscreen.dart';
import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_v3_operations_map.dart';

void main() {
  const enabled = bool.fromEnvironment(
    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
    defaultValue: false,
  );

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;

    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Widget fixture(Widget body, {double scale = 1}) {
    return MaterialApp(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        );
      },
      home: body,
    );
  }

  void verifyClock(WidgetTester tester, String key, Size size) {
    final host = find.byKey(ValueKey(key));

    expect(host, enabled ? findsOneWidget : findsNothing);

    if (!enabled) return;

    final rect = tester.getRect(host);

    expect(rect.width, greaterThan(0));
    expect(rect.height, greaterThan(0));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(size.width));
    expect(rect.bottom, lessThanOrEqualTo(size.height));

    expect(find.byKey(const ValueKey('clock.digital')), findsOneWidget);
  }

  Future<void> finish(WidgetTester tester) async {
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  }

  for (final size in [
    const Size(390, 844),
    const Size(844, 390),
    const Size(768, 1024),
    const Size(1440, 900),
    const Size(1920, 1080),
  ]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('Native fullscreen clock $size scale $scale', (tester) async {
        viewport(tester, size);

        await tester.pumpWidget(
          fixture(
            AdminMapFullscreen(
              nativeRequest: Future.value(false),
              wasAlreadyFullscreen: false,
              mapContent: const ColoredBox(color: Colors.green),
            ),
            scale: scale,
          ),
        );

        await tester.pumpAndSettle();

        verifyClock(tester, 'admin.map.native.clock.host', size);

        final exit = find.byKey(const ValueKey('admin.map.fullscreen.exit'));

        expect(exit, findsOneWidget);

        if (enabled) {
          expect(
            tester
                .getRect(exit)
                .overlaps(
                  tester.getRect(
                    find.byKey(const ValueKey('admin.map.native.clock.host')),
                  ),
                ),
            isFalse,
          );
        }

        expect(
          find.text('Window mode — browser fullscreen unavailable.'),
          findsOneWidget,
        );

        await finish(tester);
      });

      testWidgets('Expanded map clock $size scale $scale', (tester) async {
        viewport(tester, size);

        await tester.pumpWidget(
          fixture(
            const Scaffold(body: AdminV3OperationsMap(expanded: true)),
            scale: scale,
          ),
        );

        await tester.pump();

        verifyClock(tester, 'admin.map.expanded.clock.host', size);

        expect(
          find.byKey(const ValueKey('admin.map.immersive.canvas')),
          findsOneWidget,
        );

        expect(
          find.byKey(const ValueKey('admin.map.layers.toggle')),
          findsOneWidget,
        );

        expect(find.byKey(const ValueKey('admin.map.zoom.in')), findsOneWidget);

        expect(
          find.byKey(const ValueKey('admin.map.zoom.out')),
          findsOneWidget,
        );

        await finish(tester);
      });
    }
  }
}
