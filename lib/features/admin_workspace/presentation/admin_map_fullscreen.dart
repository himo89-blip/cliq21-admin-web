import 'dart:async';

import 'package:flutter/material.dart';

import '../design/royal_jade_v3.dart';
import '../platform/admin_fullscreen.dart';
import 'admin_geographic_map.dart';
import 'admin_preview_clock.dart';

class AdminMapFullscreen extends StatefulWidget {
  const AdminMapFullscreen({
    super.key,
    required this.nativeRequest,
    required this.wasAlreadyFullscreen,
    this.mapContent,
  });

  final Future<bool> nativeRequest;
  final bool wasAlreadyFullscreen;
  final Widget? mapContent;

  @override
  State<AdminMapFullscreen> createState() => _AdminMapFullscreenState();
}

class _AdminMapFullscreenState extends State<AdminMapFullscreen> {
  bool nativeAvailable = false;
  bool requestComplete = false;
  bool closing = false;

  @override
  void initState() {
    super.initState();

    widget.nativeRequest.then((active) {
      if (!mounted) {
        if (active && !widget.wasAlreadyFullscreen) {
          unawaited(exitBrowserFullscreen());
        }
        return;
      }

      setState(() {
        nativeAvailable = active;
        requestComplete = true;
      });
    });
  }

  Future<void> closeMap() async {
    if (closing) return;

    setState(() => closing = true);

    await widget.nativeRequest;

    if (!widget.wasAlreadyFullscreen) {
      await exitBrowserFullscreen();
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    if (nativeAvailable && !widget.wasAlreadyFullscreen) {
      unawaited(exitBrowserFullscreen());
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('admin.map.fullscreen.workspace'),
      backgroundColor: RoyalJadeV3.deepRoyal,
      body: Stack(
        fit: StackFit.expand,
        children: [
          widget.mapContent ?? const AdminGeographicMap(),

          Positioned(
            bottom: 56,
            right: 12,
            child: SafeArea(
              child: Material(
                color: RoyalJadeV3.deepRoyal,
                borderRadius: BorderRadius.circular(10),
                child: IconButton(
                  key: const ValueKey('admin.map.fullscreen.exit'),
                  tooltip: 'Exit map fullscreen',
                  onPressed: closing ? null : closeMap,
                  icon: const Icon(
                    Icons.fullscreen_exit,
                    color: RoyalJadeV3.softYellow,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),

          if (const bool.fromEnvironment(
            'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
            defaultValue: false,
          ))
            const Positioned(
              top: 8,
              right: 12,
              child: SafeArea(
                child: AdminPreviewClock(
                  key: ValueKey('admin.map.native.clock.host'),
                ),
              ),
            ),

          if (requestComplete && !nativeAvailable)
            const Positioned(
              left: 8,
              right: 64,
              top:
                  bool.fromEnvironment(
                    'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
                    defaultValue: false,
                  )
                  ? 160
                  : 48,
              child: SafeArea(
                child: Material(
                  color: RoyalJadeV3.deepRoyal,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Window mode — browser fullscreen unavailable.',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
