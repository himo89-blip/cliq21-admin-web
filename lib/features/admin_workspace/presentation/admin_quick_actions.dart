import 'package:flutter/material.dart';

import '../design/royal_jade_design.dart';

class AdminQuickActions extends StatelessWidget {
  const AdminQuickActions({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  static const actions = [
    (1, 'Customers', Icons.people_outline),
    (2, 'Merchants', Icons.storefront_outlined),
    (3, 'Orders', Icons.receipt_long_outlined),
    (4, 'Riders', Icons.delivery_dining),
    (5, 'Fleet', Icons.local_shipping_outlined),
    (6, 'Warehouse', Icons.warehouse_outlined),
    (7, 'Dispatch', Icons.route_outlined),
    (8, 'Finance', Icons.account_balance_wallet_outlined),
    (9, 'Security', Icons.shield_outlined),
    (10, 'Settings', Icons.settings_outlined),
  ];

  Widget shortcut(BuildContext context, (int, String, IconData) item) {
    return Material(
      color: RoyalJadeDesign.mintPearl,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('admin.shortcut.${item.$1}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => onNavigate(item.$1),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: RoyalJadeDesign.frostedMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.$3, color: RoyalJadeDesign.royalGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.$2,
                  style: const TextStyle(
                    color: RoyalJadeDesign.forestText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: RoyalJadeDesign.royalGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RoyalJadeDesign.pearlWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: RoyalJadeDesign.softJade.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: RoyalJadeDesign.royalGreen,
            ),
          ),
          const SizedBox(height: 4),
          const Text('Open an enterprise workspace.'),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(1);

              final columns = scale > 1.3
                  ? 1
                  : constraints.maxWidth >= 850
                  ? 3
                  : constraints.maxWidth >= 480
                  ? 2
                  : 1;

              final width =
                  (constraints.maxWidth - (columns - 1) * 10) / columns;

              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final item in actions)
                    SizedBox(width: width, child: shortcut(context, item)),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Preview navigation only. '
            'Operational access remains disabled.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
