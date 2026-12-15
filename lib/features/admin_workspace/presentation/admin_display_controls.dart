import 'package:flutter/material.dart';

import '../design/royal_jade_v3.dart';
import '../platform/admin_fullscreen.dart';

class AdminDashboardFullscreenButton extends StatefulWidget {
  const AdminDashboardFullscreenButton({super.key});

  @override
  State<AdminDashboardFullscreenButton> createState() =>
      _AdminDashboardFullscreenButtonState();
}

class _AdminDashboardFullscreenButtonState
    extends State<AdminDashboardFullscreenButton> {
  bool busy = false;

  Future<void> toggleFullscreen() async {
    if (busy) return;

    setState(() => busy = true);

    final exiting = browserFullscreenActive;

    final success = exiting
        ? await exitBrowserFullscreen()
        : await enterBrowserFullscreen();

    if (!mounted) return;

    setState(() => busy = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Browser fullscreen unavailable. '
            'The adaptive dashboard remains available.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const ValueKey('admin.dashboard.fullscreen'),
      tooltip: 'Toggle dashboard fullscreen',
      onPressed: busy ? null : toggleFullscreen,
      icon: const Icon(Icons.fullscreen, color: RoyalJadeV3.softYellow),
    );
  }
}
