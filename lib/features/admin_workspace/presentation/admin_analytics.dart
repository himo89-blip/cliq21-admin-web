import 'package:flutter/material.dart';

import '../design/royal_jade_design.dart';

class AdminAnalyticsPanel extends StatefulWidget {
  const AdminAnalyticsPanel({super.key});

  @override
  State<AdminAnalyticsPanel> createState() => _AdminAnalyticsPanelState();
}

class _AdminAnalyticsPanelState extends State<AdminAnalyticsPanel> {
  String period = 'Today';

  static const periods = [
    'Today',
    '7 days',
    'This month',
    '3 months',
    '12 months',
  ];

  Widget panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RoyalJadeDesign.pearlWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: RoyalJadeDesign.softJade.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: RoyalJadeDesign.royalGreen.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget heading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: RoyalJadeDesign.royalGreen,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget performance() {
    return panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('Operational performance'),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: DropdownButton<String>(
              key: const ValueKey('admin.analytics.period'),
              value: period,
              items: [
                for (final item in periods)
                  DropdownMenuItem(value: item, child: Text(item)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => period = value);
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 150),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _AnalyticsGridPainter()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: RoyalJadeDesign.mintPearl,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insights_outlined,
                          color: RoyalJadeDesign.royalGreen,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Awaiting verified data',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '$period — integration pending',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Live analytics are not enabled in this preview.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget distribution() {
    const statuses = [
      ('Delivered', RoyalJadeDesign.royalGreen),
      ('In transit', RoyalJadeDesign.softJade),
      ('Preparing', RoyalJadeDesign.signatureGold),
      ('Pending', RoyalJadeDesign.frostedMint),
    ];

    return panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('Order distribution'),
          const SizedBox(height: 16),
          Center(
            child: SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox.expand(
                    child: CustomPaint(painter: _EmptyRingPainter()),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '—',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: RoyalJadeDesign.royalGreen,
                        ),
                      ),
                      Text(
                        'No data',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final item in statuses)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.$2,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item.$1)),
                  const Text('—'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 760 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3;

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: performance()),
              const SizedBox(width: 14),
              Expanded(flex: 2, child: distribution()),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [performance(), const SizedBox(height: 14), distribution()],
        );
      },
    );
  }
}

class _AnalyticsGridPainter extends CustomPainter {
  const _AnalyticsGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = RoyalJadeDesign.frostedMint
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnalyticsGridPainter oldDelegate) => false;
}

class _EmptyRingPainter extends CustomPainter {
  const _EmptyRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    canvas.drawCircle(
      center,
      size.shortestSide / 2 - 8,
      Paint()
        ..color = RoyalJadeDesign.frostedMint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12,
    );
  }

  @override
  bool shouldRepaint(covariant _EmptyRingPainter oldDelegate) => false;
}
