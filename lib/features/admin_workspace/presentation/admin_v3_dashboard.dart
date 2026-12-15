import 'package:flutter/material.dart';

import '../design/royal_jade_v3.dart';
import '../design/admin_adaptive_display.dart';
import 'admin_analytics.dart';
import 'admin_quick_actions.dart';
import 'admin_v3_operations_map.dart';

class AdminV3Dashboard extends StatelessWidget {
  const AdminV3Dashboard({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  Widget panel(String title, Widget child) {
    return Container(
      decoration: RoyalJadeV3.panel(),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: RoyalJadeV3.royalGreen,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget metric(
    String title,
    IconData icon,
    int index, {
    bool restricted = false,
  }) {
    final foreground = restricted ? Colors.white : RoyalJadeV3.forestText;

    final accent = restricted ? RoyalJadeV3.softYellow : RoyalJadeV3.royalGreen;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('admin.metric.$title'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => onNavigate(index),
        child: Container(
          decoration: RoyalJadeV3.panel(emphasized: restricted),
          constraints: const BoxConstraints(minHeight: 106),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '—',
                          style: TextStyle(
                            color: foreground,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                restricted ? 'Authorization required' : 'Not connected',
                style: TextStyle(color: foreground, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget integrations() {
    return panel(
      'Integration status',
      Column(
        children: [
          for (final item in [
            'Identity and authorization',
            'Commerce and inventory',
            'Dispatch and delivery',
            'Financial operations',
            'Map and GPS services',
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.pending_outlined,
                    color: RoyalJadeV3.signatureGold,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                  const Text('Pending', style: TextStyle(fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget activity() {
    return panel(
      'Recent Activity',
      const Column(
        children: [
          Icon(Icons.history, color: RoyalJadeV3.softJade, size: 35),
          SizedBox(height: 12),
          Text(
            'Awaiting authorized operational records',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'No live activity feed is connected.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final display = AdminAdaptiveDisplay.of(context);

        final metricWidth = display.metricWidth(width);

        final wide = display.useMultiColumnPanels(width);

        final metrics = [
          metric('Customers', Icons.people_outline, 1),
          metric('Merchants', Icons.storefront_outlined, 2),
          metric('Active riders', Icons.delivery_dining, 4),
          metric('Orders', Icons.receipt_long_outlined, 3),
          metric(
            'Verified revenue',
            Icons.account_balance_wallet_outlined,
            8,
            restricted: true,
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _EnterpriseSignature(),
            const SizedBox(height: 12),
            Wrap(
              spacing: display.sectionGap,
              runSpacing: display.sectionGap,
              children: [
                for (final item in metrics)
                  SizedBox(width: metricWidth, child: item),
              ],
            ),
            const SizedBox(height: 16),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(flex: 2, child: AdminAnalyticsPanel()),
                  const SizedBox(width: 16),
                  Expanded(child: activity()),
                ],
              )
            else ...[
              const AdminAnalyticsPanel(),
              const SizedBox(height: 16),
              activity(),
            ],
            const SizedBox(height: 16),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: AdminQuickActions(onNavigate: onNavigate)),
                  const SizedBox(width: 12),
                  Expanded(child: integrations()),
                  const SizedBox(width: 12),
                  const Expanded(flex: 2, child: AdminV3OperationsMap()),
                ],
              )
            else ...[
              AdminQuickActions(onNavigate: onNavigate),
              const SizedBox(height: 16),
              integrations(),
              const SizedBox(height: 16),
              const AdminV3OperationsMap(),
            ],
          ],
        );
      },
    );
  }
}

class _EnterpriseSignature extends StatelessWidget {
  const _EnterpriseSignature();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: RoyalJadeV3.panel(),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _EnterpriseWorldPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.home_outlined,
                      size: 17,
                      color: RoyalJadeV3.royalGreen,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Home / Dashboard',
                        style: TextStyle(
                          color: RoyalJadeV3.royalGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Unified Commerce, Logistics & Enterprise Operations',
                  style: TextStyle(
                    color: RoyalJadeV3.forestText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 3,
                  width: 70,
                  decoration: BoxDecoration(
                    gradient: RoyalJadeV3.goldGradient,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EnterpriseWorldPainter extends CustomPainter {
  const _EnterpriseWorldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 540 || size.height < 40) {
      return;
    }

    final scale = (size.width * 0.48) / 360;
    final origin = Offset(size.width * 0.50, size.height * 0.06);

    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale, scale);

    final continents = <Path>[
      Path()
        ..moveTo(10, 25)
        ..lineTo(35, 13)
        ..lineTo(72, 14)
        ..lineTo(96, 30)
        ..lineTo(78, 49)
        ..lineTo(58, 52)
        ..lineTo(50, 77)
        ..lineTo(29, 61)
        ..lineTo(19, 43)
        ..close(),
      Path()
        ..moveTo(76, 75)
        ..lineTo(103, 84)
        ..lineTo(115, 110)
        ..lineTo(98, 148)
        ..lineTo(83, 126)
        ..lineTo(69, 101)
        ..close(),
      Path()
        ..moveTo(147, 28)
        ..lineTo(170, 13)
        ..lineTo(202, 21)
        ..lineTo(215, 37)
        ..lineTo(184, 54)
        ..lineTo(157, 47)
        ..close(),
      Path()
        ..moveTo(159, 58)
        ..lineTo(192, 58)
        ..lineTo(213, 80)
        ..lineTo(188, 125)
        ..lineTo(168, 110)
        ..lineTo(148, 79)
        ..close(),
      Path()
        ..moveTo(205, 22)
        ..lineTo(250, 9)
        ..lineTo(315, 16)
        ..lineTo(348, 36)
        ..lineTo(317, 59)
        ..lineTo(277, 53)
        ..lineTo(262, 89)
        ..lineTo(238, 66)
        ..lineTo(212, 53)
        ..close(),
      Path()
        ..moveTo(278, 108)
        ..lineTo(316, 99)
        ..lineTo(340, 115)
        ..lineTo(319, 137)
        ..lineTo(286, 130)
        ..close(),
    ];

    final dots = Paint()..color = RoyalJadeV3.softJade.withValues(alpha: 0.20);

    for (final continent in continents) {
      canvas.save();
      canvas.clipPath(continent);

      for (double x = 0; x <= 360; x += 5) {
        for (double y = 0; y <= 150; y += 5) {
          canvas.drawCircle(Offset(x, y), 1.25, dots);
        }
      }

      canvas.restore();
    }

    final line = Paint()
      ..color = RoyalJadeV3.signatureGold.withValues(alpha: 0.52)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final route = Path()
      ..moveTo(65, 46)
      ..quadraticBezierTo(123, -8, 180, 43)
      ..quadraticBezierTo(240, -12, 300, 48);

    canvas.drawPath(route, line);

    final node = Paint()
      ..color = RoyalJadeV3.signatureGold.withValues(alpha: 0.72);

    for (final point in const [
      Offset(65, 46),
      Offset(180, 43),
      Offset(300, 48),
    ]) {
      canvas.drawCircle(point, 3, node);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EnterpriseWorldPainter oldDelegate) => false;
}
