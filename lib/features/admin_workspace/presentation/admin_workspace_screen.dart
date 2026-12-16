import 'package:flutter/material.dart';

import '../design/royal_jade_design.dart';
import '../design/royal_jade_v3.dart';
import 'admin_display_controls.dart';
import '../design/admin_adaptive_display.dart';
import 'admin_module_panel.dart';
import 'admin_v3_dashboard.dart';
import 'admin_preview_clock.dart';

class AdminWorkspaceScreen extends StatefulWidget {
  const AdminWorkspaceScreen({super.key});

  @override
  State<AdminWorkspaceScreen> createState() => _AdminWorkspaceScreenState();
}

class _AdminWorkspaceScreenState extends State<AdminWorkspaceScreen> {
  int selected = 0;

  static const modules = [
    (
      'Home Dashboard',
      Icons.dashboard_outlined,
      'Enterprise operational overview',
    ),
    ('Customers', Icons.people_outline, 'Customer management'),
    (
      'Merchants',
      Icons.storefront_outlined,
      'Merchant and supplier management',
    ),
    ('Orders', Icons.receipt_long_outlined, 'Order lifecycle monitoring'),
    ('Riders', Icons.delivery_dining, 'Rider identity and assignments'),
    ('Fleet', Icons.local_shipping_outlined, 'Vehicle and driver management'),
    (
      'Warehouse',
      Icons.warehouse_outlined,
      'Warehouse and inventory operations',
    ),
    ('Dispatch', Icons.route_outlined, 'Delivery and logistics coordination'),
    (
      'Finance',
      Icons.account_balance_wallet_outlined,
      'Restricted financial operations',
    ),
    ('Security', Icons.shield_outlined, 'Authorization and audit management'),
    ('Settings', Icons.settings_outlined, 'System configuration'),
    (
      'Live Operations',
      Icons.monitor_heart_outlined,
      'Live operational coordination',
    ),
    (
      'Regional Operations',
      Icons.public,
      'Regional coverage and service operations',
    ),
    (
      'Suppliers',
      Icons.business_outlined,
      'Supplier and procurement management',
    ),
    (
      'Products',
      Icons.inventory_2_outlined,
      'Canonical catalog and product management',
    ),
    ('Membership', Icons.card_membership, 'Approved membership administration'),
    ('Rewards', Icons.stars_outlined, 'Authorized customer rewards'),
    (
      'Customer Support',
      Icons.support_agent,
      'Customer assistance and case management',
    ),
    (
      'Cargo & Parcel',
      Icons.local_shipping_outlined,
      'Cargo and parcel fulfillment',
    ),
    ('B2B Enterprise', Icons.apartment, 'Corporate and enterprise operations'),
    (
      'Asset Custody',
      Icons.inventory_outlined,
      'Authorized asset custody records',
    ),
    (
      'Payments & COD',
      Icons.payments_outlined,
      'Payment verification and COD monitoring',
    ),
    (
      'Settlements',
      Icons.account_balance_outlined,
      'Reconciled settlement operations',
    ),
    (
      'Analytics',
      Icons.analytics_outlined,
      'Enterprise operational intelligence',
    ),
  ];

  void navigate(int index) {
    setState(() => selected = index);
  }

  Widget navigation({required bool drawer}) {
    return Material(
      color: RoyalJadeDesign.royalGreen,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CLIQ21',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'ADMIN COMMAND CENTER\nPOWERED BY SKYBEAM',
                    style: TextStyle(
                      color: RoyalJadeDesign.softYellow,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < modules.length; i++)
              ListTile(
                key: ValueKey('admin.nav.$i'),
                selected: selected == i,
                selectedTileColor: RoyalJadeV3.softYellow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: Icon(
                  modules[i].$2,
                  color: selected == i ? RoyalJadeV3.deepRoyal : Colors.white,
                ),
                title: Text(
                  modules[i].$1,
                  style: TextStyle(
                    color: selected == i ? RoyalJadeV3.deepRoyal : Colors.white,
                    fontWeight: selected == i
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                onTap: () {
                  navigate(i);
                  if (drawer) Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget previewNotice() {
    return Container(
      key: const ValueKey('admin.preview.disclosure'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'DEVELOPER PREVIEW — No live data. '
        'Production access and operational mutations are disabled.',
        style: TextStyle(color: Color(0xFF644D13), fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget metric(String title, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: RoyalJadeDesign.pearlWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: RoyalJadeDesign.softJade.withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: RoyalJadeDesign.royalGreen.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -26,
            bottom: -32,
            child: IgnorePointer(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: RoyalJadeDesign.frostedMint.withValues(alpha: 0.32),
                  border: Border.all(
                    color: RoyalJadeDesign.signatureGold.withValues(
                      alpha: 0.25,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 3,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      RoyalJadeDesign.softJade,
                      RoyalJadeDesign.signatureGold,
                      RoyalJadeDesign.softYellow,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 180 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.3;

                    final symbol = Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: RoyalJadeDesign.frostedMint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: RoyalJadeDesign.royalGreen),
                    );

                    final content = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: RoyalJadeDesign.forestText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Text(
                          '—',
                          style: TextStyle(
                            fontSize: 26,
                            color: RoyalJadeDesign.royalGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text('Not connected'),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [symbol, const SizedBox(height: 8), content],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        symbol,
                        const SizedBox(width: 12),
                        Expanded(child: content),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget workspaceHeading() {
    const clockEnabled = bool.fromEnvironment(
      'CLIQ21_ADMIN_PREVIEW_CLOCK_ENABLED',
      defaultValue: false,
    );

    final heading = Text(
      selected == 0 ? 'Enterprise Dashboard' : modules[selected].$1,
      style: const TextStyle(
        fontSize: 28,
        color: RoyalJadeDesign.royalGreen,
        fontWeight: FontWeight.w800,
      ),
    );

    if (!clockEnabled) return heading;

    const clock = AdminPreviewClock(
      key: ValueKey('admin.workspace.clock.host'),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);

        final horizontal = constraints.maxWidth >= 620 && scale <= 1.3;

        if (horizontal) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: heading),
              const SizedBox(width: 16),
              clock,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerRight, child: clock),
          ],
        );
      },
    );
  }

  Widget overview() {
    return AdminV3Dashboard(onNavigate: navigate);
  }

  Widget modulePage() {
    final module = modules[selected];

    return AdminModulePanel(
      key: ValueKey('admin.panel.$selected'),
      index: selected,
      description: module.$3,
      icon: module.$2,
      onBack: () => navigate(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final display = AdminAdaptiveDisplay.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 960 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3;

        return Scaffold(
          appBar: AppBar(
            actions: const [
              AdminDashboardFullscreenButton(),
              SizedBox(width: 8),
            ],

            backgroundColor: RoyalJadeDesign.royalGreen,
            foregroundColor: Colors.white,
            flexibleSpace: const RoyalJadeArtwork(isHeader: true),
            title: const Text('CLIQ21 Admin Command Center'),
          ),
          drawer: wide ? null : Drawer(child: navigation(drawer: true)),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RoyalJadeV3.backgroundGradient,
                ),
              ),
              SafeArea(
                child: Row(
                  children: [
                    if (wide)
                      SizedBox(
                        width: display.sidebarWidth,
                        child: navigation(drawer: false),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const ValueKey('admin.workspace.page'),
                        padding: EdgeInsets.all(display.pagePadding),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                previewNotice(),
                                const SizedBox(height: 20),
                                workspaceHeading(),
                                const SizedBox(height: 16),
                                if (selected == 0) overview() else modulePage(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
