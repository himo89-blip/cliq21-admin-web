import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/royal_jade_v3.dart';

class AdminGeographicMap extends StatefulWidget {
  const AdminGeographicMap({super.key});

  @override
  State<AdminGeographicMap> createState() => _AdminGeographicMapState();
}

class _AdminGeographicMapState extends State<AdminGeographicMap> {
  static const initialCenter = LatLng(7.1907, 125.4553);

  static const initialZoom = 11.0;
  static const minZoom = 5.0;
  static const maxZoom = 19.0;

  final MapController controller = MapController();

  bool ready = false;
  bool tileError = false;
  double zoom = initialZoom;

  void changeZoom(double delta) {
    if (!ready) return;

    final target = (controller.camera.zoom + delta)
        .clamp(minZoom, maxZoom)
        .toDouble();

    controller.move(controller.camera.center, target);
  }

  void recenter() {
    if (!ready) return;

    controller.move(initialCenter, initialZoom);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: initialZoom,
            minZoom: minZoom,
            maxZoom: maxZoom,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: () {
              if (!mounted) return;

              setState(() => ready = true);
            },
            onPositionChanged: (camera, hasGesture) {
              if (!mounted) return;

              if (camera.zoom != zoom) {
                setState(() => zoom = camera.zoom);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.cliq21.admin',
              maxNativeZoom: 19,
              keepBuffer: 1,
              panBuffer: 0,
              errorTileCallback: (tile, error, stackTrace) {
                if (!mounted || tileError) return;

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && !tileError) {
                    setState(() => tileError = true);
                  }
                });
              },
            ),
          ],
        ),
        Positioned(
          top: 8,
          left: 8,
          right: 64,
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: RoyalJadeV3.deepRoyal,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Geographic preview — no live GPS',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Material(
            color: RoyalJadeV3.deepRoyal,
            borderRadius: BorderRadius.circular(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const ValueKey('admin.geo.zoom.in'),
                  tooltip: 'Geographic zoom in',
                  onPressed: ready && zoom < maxZoom
                      ? () => changeZoom(1)
                      : null,
                  icon: const Icon(Icons.add),
                  color: Colors.white,
                ),
                IconButton(
                  key: const ValueKey('admin.geo.zoom.out'),
                  tooltip: 'Geographic zoom out',
                  onPressed: ready && zoom > minZoom
                      ? () => changeZoom(-1)
                      : null,
                  icon: const Icon(Icons.remove),
                  color: Colors.white,
                ),
                IconButton(
                  key: const ValueKey('admin.geo.recenter'),
                  tooltip: 'Recenter geographic map',
                  onPressed: ready ? recenter : null,
                  icon: const Icon(Icons.my_location),
                  color: RoyalJadeV3.softYellow,
                ),
              ],
            ),
          ),
        ),
        if (tileError)
          Positioned(
            bottom: 42,
            left: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: const Color(0xFFFFF5D6),
              child: const Text(
                'Some map tiles are unavailable. '
                'Check network or provider availability.',
              ),
            ),
          ),
        Positioned(
          bottom: 4,
          right: 4,
          child: Material(
            color: RoyalJadeV3.mintSurface,
            borderRadius: BorderRadius.circular(4),
            child: TextButton(
              onPressed: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
