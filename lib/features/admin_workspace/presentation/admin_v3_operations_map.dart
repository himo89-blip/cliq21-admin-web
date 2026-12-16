import 'package:flutter/material.dart';

import '../design/royal_jade_v3.dart';
import '../platform/admin_fullscreen.dart';
import 'admin_map_fullscreen.dart';
import '../design/admin_adaptive_display.dart';
import 'admin_geographic_map.dart';
import 'admin_preview_clock.dart';

class AdminV3OperationsMap extends StatefulWidget {
  const AdminV3OperationsMap({super.key, this.expanded = false});

  final bool expanded;

  @override
  State<AdminV3OperationsMap> createState() => _AdminV3OperationsMapState();
}

class _AdminV3OperationsMapState extends State<AdminV3OperationsMap> {
  final TransformationController transform = TransformationController();

  final Set<String> layers = {
    'Riders',
    'Orders',
    'Fleet',
    'Warehouses',
    'Dispatch zones',
  };

  double zoom = 1;
  bool geographicEnabled = const bool.fromEnvironment(
    'ADMIN_GEOGRAPHIC_PREVIEW',
    defaultValue: false,
  );

  bool showLayers = false;

  void adjustZoom(double delta) {
    setState(() {
      zoom = (zoom + delta).clamp(1.0, 4.0).toDouble();
      transform.value = Matrix4.diagonal3Values(zoom, zoom, 1);
    });
  }

  void recenter() {
    setState(() {
      zoom = 1;
      transform.value = Matrix4.identity();
    });
  }

  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  void openMapFullscreen() {
    final wasAlreadyFullscreen = browserFullscreenActive;

    final request = enterBrowserFullscreen();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminMapFullscreen(
          nativeRequest: request,
          wasAlreadyFullscreen: wasAlreadyFullscreen,
        ),
      ),
    );
  }

  void expandMap() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: RoyalJadeV3.mintBackground,
          appBar: AppBar(
            backgroundColor: RoyalJadeV3.royalGreen,
            foregroundColor: Colors.white,
            title: const Text('Operations Command Center'),
            actions: [
              TextButton.icon(
                key: const ValueKey('admin.map.exit'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.fullscreen_exit,
                  color: RoyalJadeV3.softYellow,
                ),
                label: const Text(
                  'Exit Full Screen',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: AdminV3OperationsMap(expanded: true),
            ),
          ),
        ),
      ),
    );
  }

  Widget mapCanvas() {
    if (geographicEnabled) {
      return const AdminGeographicMap();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        InteractiveViewer(
          transformationController: transform,
          minScale: 1,
          maxScale: 4,
          onInteractionEnd: (_) {
            setState(() {
              zoom = transform.value.getMaxScaleOnAxis();
            });
          },
          child: SizedBox.expand(
            child: CustomPaint(painter: _MapGridPainter()),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 64, 36),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Icon(
                    Icons.map_outlined,
                    size: 54,
                    color: RoyalJadeV3.softYellow,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: Container(
            decoration: BoxDecoration(
              color: RoyalJadeV3.deepRoyal,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: RoyalJadeV3.mintBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const ValueKey('admin.map.zoom.in'),
                  tooltip: 'Zoom in',
                  onPressed: zoom < 4 ? () => adjustZoom(0.5) : null,
                  icon: const Icon(Icons.add),
                  color: Colors.white,
                ),
                IconButton(
                  key: const ValueKey('admin.map.zoom.out'),
                  tooltip: 'Zoom out',
                  onPressed: zoom > 1 ? () => adjustZoom(-0.5) : null,
                  icon: const Icon(Icons.remove),
                  color: Colors.white,
                ),
                IconButton(
                  key: const ValueKey('admin.map.recenter'),
                  tooltip: 'Reset preview canvas',
                  onPressed: recenter,
                  icon: const Icon(Icons.my_location),
                  color: RoyalJadeV3.softYellow,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 12,
          bottom: 12,
          child: Text(
            'Preview zoom: ${zoom.toStringAsFixed(1)}x',
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget layerControls() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final layer in [
          'Riders',
          'Orders',
          'Fleet',
          'Warehouses',
          'Dispatch zones',
          'Heatmap',
          'Traffic',
        ])
          FilterChip(
            key: ValueKey('admin.map.layer.$layer'),
            label: Text(layer),
            selected: layers.contains(layer),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  layers.add(layer);
                } else {
                  layers.remove(layer);
                }
              });
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final canvas = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(color: RoyalJadeV3.deepRoyal, child: mapCanvas()),
    );

    if (widget.expanded) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final panelWidth = (constraints.maxWidth - 24)
              .clamp(0.0, 300.0)
              .toDouble();

          final panelHeight = (constraints.maxHeight - 92)
              .clamp(0.0, 440.0)
              .toDouble();

          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: SizedBox.expand(
                  key: const ValueKey('admin.map.immersive.canvas'),
                  child: canvas,
                ),
              ),

              Positioned(
                top: 40,
                left: 8,
                child: Material(
                  color: RoyalJadeV3.deepRoyal,
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const ValueKey('admin.map.layers.toggle'),
                        tooltip: showLayers
                            ? 'Hide map layers'
                            : 'Show map layers',
                        onPressed: () {
                          setState(() {
                            showLayers = !showLayers;
                          });
                        },
                        icon: Icon(
                          showLayers ? Icons.close : Icons.layers_outlined,
                          color: RoyalJadeV3.softYellow,
                        ),
                      ),

                      IconButton(
                        key: const ValueKey('admin.map.native.enter'),
                        tooltip: 'Enter map fullscreen',
                        onPressed: geographicEnabled ? openMapFullscreen : null,
                        icon: const Icon(
                          Icons.fullscreen,
                          color: RoyalJadeV3.softYellow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (showLayers)
                Positioned(
                  top: 92,
                  left: 8,
                  child: SizedBox(
                    width: panelWidth,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: panelHeight),
                      child: Material(
                        color: RoyalJadeV3.mintSurface,
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Map Layers',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: RoyalJadeV3.royalGreen,
                                ),
                              ),

                              const SizedBox(height: 6),

                              const Text(
                                'Operational layers — preview selection only',
                                style: TextStyle(fontSize: 11),
                              ),

                              const SizedBox(height: 10),

                              layerControls(),

                              const Divider(),

                              SwitchListTile(
                                key: const ValueKey(
                                  'admin.map.geographic.toggle',
                                ),
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Geographic street map'),
                                subtitle: const Text('Development preview'),
                                value: geographicEnabled,
                                onChanged: (value) {
                                  setState(() {
                                    geographicEnabled = value;
                                  });
                                },
                              ),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      showLayers = false;
                                    });
                                  },
                                  child: const Text('Close layers'),
                                ),
                              ),
                            ],
                          ),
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
                  right: 8,
                  child: AdminPreviewClock(
                    key: ValueKey('admin.map.expanded.clock.host'),
                  ),
                ),

              if (!geographicEnabled)
                Positioned(
                  left: 8,
                  right: 64,
                  top:
                      const bool.fromEnvironment(
                        'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
                        defaultValue: false,
                      )
                      ? 164
                      : 8,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      color: RoyalJadeV3.deepRoyal,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Text(
                          'Geographic imagery and GPS data are not connected.',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: RoyalJadeV3.panel(emphasized: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Operations Map',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('admin.map.expand'),
                onPressed: expandMap,
                icon: const Icon(
                  Icons.fullscreen,
                  color: RoyalJadeV3.softYellow,
                ),
                label: const Text(
                  'Expand Map',
                  style: TextStyle(color: Colors.white),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: RoyalJadeV3.signatureGold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              key: const ValueKey('admin.map.dashboard.fullscreen'),
              tooltip: 'Open map fullscreen',
              onPressed: geographicEnabled ? openMapFullscreen : null,
              icon: const Icon(Icons.fullscreen, color: RoyalJadeV3.softYellow),
            ),
          ),
          SizedBox(
            height: AdminAdaptiveDisplay.of(context).dashboardMapHeight,
            child: canvas,
          ),
          const SizedBox(height: 12),
          Text(
            geographicEnabled
                ? 'Geographic street map preview'
                : 'Map provider integration pending',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'No live rider locations',
            style: TextStyle(color: RoyalJadeV3.mintLight, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = RoyalJadeV3.mintLight.withValues(alpha: 0.12)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) => false;
}
