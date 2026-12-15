import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/enquiry.dart';
import '../services/marketplace_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/fabric_artwork.dart';
import '../widgets/status_badge.dart';

class EnquiriesScreen extends StatefulWidget {
  final AppUser user;

  const EnquiriesScreen({super.key, required this.user});

  @override
  State<EnquiriesScreen> createState() => _EnquiriesScreenState();
}

class _EnquiriesScreenState extends State<EnquiriesScreen> {
  String _statusFilter = 'all';

  static const _filters = [
    ('all', 'All'),
    ('new', 'New'),
    ('contacted', 'Contacted'),
    ('quoted', 'Quoted'),
    ('closed', 'Closed'),
  ];

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enquiries & RFQs'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: ListenableBuilder(
        listenable: marketplace,
        builder: (context, _) {
          final allItems = marketplace.enquiriesForUser(widget.user);
          final items = _statusFilter == 'all'
              ? allItems
              : allItems.where((e) => e.status == _statusFilter).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filters
                            .map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(f.$2),
                                  selected: _statusFilter == f.$1,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = f.$1),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (items.isEmpty)
                      const EmptyStateView(
                        title: 'No enquiries found',
                        subtitle:
                            'New quotation requests and updates will appear here.',
                      )
                    else
                      ...items.map(
                        (enquiry) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _EnquiryCard(
                            enquiry: enquiry,
                            isManufacturer: widget.user.role == 'manufacturer',
                            onUpdateStatus: (status) =>
                                marketplace.updateEnquiryStatus(enquiry.id, status),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EnquiryCard extends StatelessWidget {
  final FabricEnquiry enquiry;
  final bool isManufacturer;
  final ValueChanged<String> onUpdateStatus;

  const _EnquiryCard({
    required this.enquiry,
    required this.isManufacturer,
    required this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    final qtyDisplay = enquiry.quantity == enquiry.quantity.roundToDouble()
        ? '${enquiry.quantity.toInt()}'
        : '${enquiry.quantity}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FabricArtwork(category: enquiry.category, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              enquiry.productName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          StatusBadge(status: enquiry.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Qty: $qtyDisplay ${enquiry.unit} · Buyer: ${enquiry.customerName} · Mill: ${enquiry.manufacturerName}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (enquiry.message.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Text(
                  enquiry.message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
            if (isManufacturer) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: enquiry.status == 'contacted'
                        ? null
                        : () => onUpdateStatus('contacted'),
                    child: const Text('Mark Contacted'),
                  ),
                  OutlinedButton(
                    onPressed: enquiry.status == 'quoted'
                        ? null
                        : () => onUpdateStatus('quoted'),
                    child: const Text('Mark Quoted'),
                  ),
                  TextButton(
                    onPressed: enquiry.status == 'closed'
                        ? null
                        : () => onUpdateStatus('closed'),
                    child: const Text('Close Enquiry'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
