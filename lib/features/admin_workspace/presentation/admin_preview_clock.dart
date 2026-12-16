import 'package:flutter/material.dart';

import '../../../core/universal_clock/clock_country_directory.dart';
import '../../../core/universal_clock/country_selectable_clock.dart';

/// Standalone Admin preview clock.
///
/// Display-only local time.
/// Does not establish operational authority, identity,
/// transaction time or access to production records.
class AdminPreviewClock extends StatelessWidget {
  const AdminPreviewClock({
    super.key,
    this.compactHeader = false,
    this.enabled = const bool.fromEnvironment(
      'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
      defaultValue: false,
    ),
  });

  final bool enabled;
  final bool compactHeader;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return const SizedBox.shrink();
    }

    final defaultOption = ClockCountryDirectory.global.firstWhere(
      (option) => option.zone == 'Asia/Manila',
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compactHeader ? 156 : 240),
      child: CountrySelectableClock(
        key: const ValueKey('admin.preview.clock'),
        defaultOption: defaultOption,
        enabled: enabled,
        allowSwitch: true,
        compactHeader: compactHeader,
      ),
    );
  }
}
