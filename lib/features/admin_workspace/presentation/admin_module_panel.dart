import 'package:flutter/material.dart';

import '../design/royal_jade_design.dart';

class AdminModuleSpec {
  const AdminModuleSpec(this.id, this.metrics, this.fields, this.workflow);

  final String id;
  final List<String> metrics;
  final List<String> fields;
  final List<String> workflow;
}

const adminModuleSpecs = <int, AdminModuleSpec>{
  1: AdminModuleSpec(
    "customers",
    [
      "Registered customers",
      "Active accounts",
      "Pending verification",
      "Restricted accounts",
    ],
    ["Customer reference", "Account status", "Verification", "Order history"],
    ["Identity verification", "Account review", "Customer assistance"],
  ),
  2: AdminModuleSpec(
    "merchants",
    [
      "Registered merchants",
      "Active stores",
      "Pending verification",
      "Open issues",
    ],
    ["Merchant reference", "Store", "Branch", "Status"],
    ["Merchant verification", "Branch management", "Catalog coordination"],
  ),
  3: AdminModuleSpec(
    "orders",
    ["Total orders", "Awaiting payment", "Preparing", "On delivery"],
    [
      "Order reference",
      "Commerce corridor",
      "Payment status",
      "Fulfillment status",
    ],
    [
      "Checkout verification",
      "Merchant preparation",
      "Dispatch",
      "Delivery confirmation",
    ],
  ),
  4: AdminModuleSpec(
    "riders",
    [
      "Registered riders",
      "Available riders",
      "Active assignments",
      "Pending accreditation",
    ],
    ["Rider reference", "Account status", "Availability", "Assignment"],
    ["Identity review", "Accreditation", "Assignment monitoring"],
  ),
  5: AdminModuleSpec(
    "fleet",
    [
      "Registered vehicles",
      "Available vehicles",
      "Assigned vehicles",
      "Inspection pending",
    ],
    ["Vehicle reference", "Vehicle category", "Accreditation", "Capacity"],
    ["Vehicle verification", "Capacity review", "Fleet assignment"],
  ),
  6: AdminModuleSpec(
    "warehouse",
    [
      "Warehouse locations",
      "Stock records",
      "Pending transfers",
      "Inventory exceptions",
    ],
    ["Warehouse reference", "Stock reference", "Quantity", "Movement status"],
    ["Inventory receiving", "Stock reservation", "Cargo handover"],
  ),
  7: AdminModuleSpec(
    "dispatch",
    [
      "Available assignments",
      "Assigned jobs",
      "In transit",
      "Delivery exceptions",
    ],
    [
      "Assignment reference",
      "Order reference",
      "Delivery status",
      "Tracking status",
    ],
    [
      "Eligibility check",
      "Assignment",
      "Pickup verification",
      "Delivery tracking",
    ],
  ),
  8: AdminModuleSpec(
    "finance",
    [
      "Verified revenue",
      "Pending liabilities",
      "Reconciliation cases",
      "Financial exceptions",
    ],
    ["Journal reference", "Currency", "Accounting category", "Reconciliation"],
    ["Ledger verification", "Reconciliation", "Authorized financial review"],
  ),
  9: AdminModuleSpec(
    "security",
    [
      "Access reviews",
      "Security cases",
      "Pending verification",
      "Revoked access",
    ],
    ["Case reference", "Permission scope", "Review status", "Audit reference"],
    ["Identity assurance", "Access review", "Incident investigation"],
  ),
  10: AdminModuleSpec(
    "audit_settings",
    [
      "Configuration reviews",
      "Audit events",
      "Pending approvals",
      "Policy exceptions",
    ],
    ["Audit reference", "Policy version", "Review status", "Timestamp"],
    ["Configuration review", "Change approval", "Audit verification"],
  ),
  11: AdminModuleSpec(
    "live_operations",
    [
      "Active operations",
      "Open assignments",
      "Service exceptions",
      "Pending actions",
    ],
    ["Operation reference", "Service type", "Region", "Operational status"],
    ["Service monitoring", "Exception review", "Operational coordination"],
  ),
  12: AdminModuleSpec(
    "regional_operations",
    ["Active zones", "Merchant hubs", "Available fleet", "Coverage gaps"],
    ["Region", "Service zone", "Coverage status", "Capacity"],
    ["Serviceability review", "Capacity planning", "Regional performance"],
  ),
  13: AdminModuleSpec(
    "suppliers",
    [
      "Registered suppliers",
      "Active suppliers",
      "Pending review",
      "Supply exceptions",
    ],
    ["Supplier reference", "Organization", "Category", "Status"],
    ["Supplier verification", "Procurement review", "Supply coordination"],
  ),
  14: AdminModuleSpec(
    "products",
    [
      "Catalog products",
      "Available products",
      "Out of stock",
      "Pending review",
    ],
    ["Product reference", "Merchant", "Category", "Availability"],
    ["Catalog review", "Inventory verification", "Pricing policy review"],
  ),
  15: AdminModuleSpec(
    "membership",
    [
      "Active memberships",
      "Pending renewals",
      "Expired plans",
      "Entitlement cases",
    ],
    ["Membership reference", "Plan version", "Entitlement status", "Expiry"],
    ["Plan review", "Entitlement verification", "Renewal status"],
  ),
  16: AdminModuleSpec(
    "rewards",
    [
      "Verified rewards",
      "Eligible accounts",
      "Pending review",
      "Adjustment cases",
    ],
    ["Reward reference", "Account reference", "Policy version", "Status"],
    [
      "Eligibility review",
      "Ledger verification",
      "Authorized deterministic benefits",
    ],
  ),
  17: AdminModuleSpec(
    "customer_support",
    ["Open cases", "Awaiting response", "Under review", "Resolved cases"],
    ["Case reference", "Category", "Priority", "Status"],
    ["Case intake", "Authorized review", "Resolution tracking"],
  ),
  18: AdminModuleSpec(
    "cargo_parcel",
    [
      "Pending shipments",
      "Ready for pickup",
      "In transit",
      "Custody exceptions",
    ],
    ["Shipment reference", "Service type", "Custody status", "Delivery status"],
    ["Cargo acceptance", "Custody verification", "Delivery monitoring"],
  ),
  19: AdminModuleSpec(
    "b2b_enterprise",
    [
      "Enterprise accounts",
      "Active organizations",
      "Pending approval",
      "Service exceptions",
    ],
    ["Organization reference", "Branch", "Contract status", "Service scope"],
    [
      "Organization verification",
      "Workspace review",
      "Enterprise coordination",
    ],
  ),
  20: AdminModuleSpec(
    "asset_custody",
    [
      "Registered assets",
      "Assigned assets",
      "Pending handovers",
      "Custody exceptions",
    ],
    ["Asset reference", "Custody reference", "Location scope", "Status"],
    ["Asset registration review", "Handover review", "Custody reconciliation"],
  ),
  21: AdminModuleSpec(
    "payments_cod",
    [
      "Verified payments",
      "Pending payments",
      "COD obligations",
      "Payment exceptions",
    ],
    ["Payment reference", "Currency", "Payment method", "Verification status"],
    ["Payment verification", "COD monitoring", "Provider reconciliation"],
  ),
  22: AdminModuleSpec(
    "settlements",
    [
      "Pending settlements",
      "Eligible payables",
      "Processing payouts",
      "Reconciliation cases",
    ],
    ["Settlement reference", "Payable category", "Currency", "Status"],
    ["Eligibility review", "Reconciliation", "Authorized payout review"],
  ),
  23: AdminModuleSpec(
    "analytics",
    [
      "Commerce activity",
      "Fulfillment activity",
      "Service performance",
      "Verified revenue",
    ],
    ["Reporting period", "Region", "Commerce corridor", "Metric category"],
    ["Metric validation", "Scoped reporting", "Performance analysis"],
  ),
};

class AdminModulePanel extends StatefulWidget {
  const AdminModulePanel({
    super.key,
    required this.index,
    required this.description,
    required this.icon,
    required this.onBack,
  });

  final int index;
  final String description;
  final IconData icon;
  final VoidCallback onBack;

  @override
  State<AdminModulePanel> createState() => _AdminModulePanelState();
}

class _AdminModulePanelState extends State<AdminModulePanel> {
  String status = 'All';
  String corridor = 'All';
  String query = '';

  Widget panel(Widget child) {
    return Card(
      color: RoyalJadeDesign.pearlWhite,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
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

  Widget selector({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = adminModuleSpecs[widget.index]!;

    return Column(
      key: ValueKey('admin.module.${spec.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(widget.icon, size: 32, color: RoyalJadeDesign.royalGreen),
              const SizedBox(height: 12),
              heading(widget.description),
              const SizedBox(height: 8),
              const Text(
                'Module preview only. '
                'Live access requires server authorization.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);

            final columns = scale > 1.3
                ? 1
                : constraints.maxWidth >= 800
                ? 4
                : constraints.maxWidth >= 460
                ? 2
                : 1;

            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final metric in spec.metrics)
                  SizedBox(
                    width: width,
                    child: panel(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(metric),
                          const SizedBox(height: 8),
                          const Text(
                            '—',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: RoyalJadeDesign.royalGreen,
                            ),
                          ),
                          const Text('Not connected'),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading('Record registry'),
              const SizedBox(height: 8),
              const Text('Preview filters only. No live data queries.'),
              const SizedBox(height: 16),
              TextField(
                key: ValueKey('admin.search.${spec.id}'),
                onChanged: (value) {
                  setState(() => query = value);
                },
                decoration: const InputDecoration(
                  labelText: 'Search record reference',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              selector(
                label: 'Status',
                value: status,
                options: const [
                  'All',
                  'Pending',
                  'Active',
                  'Completed',
                  'Restricted',
                ],
                onChanged: (value) {
                  setState(() => status = value);
                },
              ),
              if (widget.index == 3) ...[
                const SizedBox(height: 12),
                selector(
                  label: 'Commerce corridor',
                  value: corridor,
                  options: const [
                    'All',
                    'Domestic Philippines',
                    'OFW Cross-Country',
                  ],
                  onChanged: (value) {
                    setState(() => corridor = value);
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'OFW business engine integration pending. '
                  'No international ordering enabled.',
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Preview selection: $status'
                '${widget.index == 3 ? " / $corridor" : ""}',
              ),
              if (query.isNotEmpty) const Text('Search reference entered'),
              const Divider(height: 32),
              heading('Planned record fields'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final field in spec.fields) Chip(label: Text(field)),
                ],
              ),
              const SizedBox(height: 24),
              const Icon(
                Icons.storage_outlined,
                size: 36,
                color: RoyalJadeDesign.softJade,
              ),
              const SizedBox(height: 12),
              const Text(
                'Awaiting authorized backend integration',
                textAlign: TextAlign.center,
              ),
              const Text(
                'No live records available.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading('Operational workflow'),
              const SizedBox(height: 12),
              for (var step = 0; step < spec.workflow.length; step++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: RoyalJadeDesign.frostedMint,
                    child: Text('${step + 1}'),
                  ),
                  title: Text(spec.workflow[step]),
                  subtitle: const Text(
                    'Awaiting certified backend integration',
                  ),
                ),
              const SizedBox(height: 12),
              const OutlinedButton(
                onPressed: null,
                child: Text('Operations disabled'),
              ),
              TextButton.icon(
                key: const ValueKey('admin.back.overview'),
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Overview'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
