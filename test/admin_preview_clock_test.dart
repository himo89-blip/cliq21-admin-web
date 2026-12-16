import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cliq21_mobile/core/universal_clock/country_selectable_clock.dart';
import 'package:cliq21_mobile/features/admin_workspace/presentation/admin_preview_clock.dart';

void main() {
  Widget fixture({required bool enabled}) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topRight,
          child: AdminPreviewClock(enabled: enabled),
        ),
      ),
    );
  }

  testWidgets('Disabled preview clock remains hidden', (tester) async {
    await tester.pumpWidget(fixture(enabled: false));

    expect(find.byType(CountrySelectableClock), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Enabled Admin clock defaults to Philippines', (tester) async {
    await tester.pumpWidget(fixture(enabled: true));

    await tester.pump();

    final finder = find.byKey(const ValueKey('admin.preview.clock'));

    expect(finder, findsOneWidget);

    final clock = tester.widget<CountrySelectableClock>(finder);

    expect(clock.defaultOption.zone, 'Asia/Manila');

    expect(clock.allowSwitch, isTrue);

    expect(find.byKey(const ValueKey('clock.digital')), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Admin clock country selector is available', (tester) async {
    await tester.pumpWidget(fixture(enabled: true));

    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('clock.switchCountry')));

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('clock.country.search')), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Admin preview activation follows build flag', (tester) async {
    const enabled = bool.fromEnvironment(
      'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
      defaultValue: false,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: AdminPreviewClock(),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(
      find.byType(CountrySelectableClock),
      enabled ? findsOneWidget : findsNothing,
    );

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
