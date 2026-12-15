import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/marketplace_service.dart';
import '../theme/app_theme.dart';
import '../widgets/fabric_artwork.dart';
import '../widgets/status_badge.dart';

class ProductDetailScreen extends StatefulWidget {
  final FabricProduct product;
  final AppUser user;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.user,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _quantityController = TextEditingController(text: '50');
  final _messageController = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitEnquiry() async {
    final qty = double.tryParse(_quantityController.text.trim());
    if (qty == null || qty <= 0) {
      setState(() => _error = 'Please enter a valid quantity greater than 0.');
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });

    await MarketplaceService.instance.createEnquiry(
      product: widget.product,
      customerName: widget.user.name,
      quantity: qty,
      message: _messageController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Enquiry sent to ${widget.product.manufacturerName}.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final canEnquire = widget.user.role == 'customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fabric Specifications'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;

                final previewCard = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: FabricArtwork(
                            category: p.category,
                            size: 180,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(status: p.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₹${p.price} / ${p.unit}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: AppTheme.border),
                        const SizedBox(height: 12),
                        _SpecRow(label: 'Category', value: p.category),
                        _SpecRow(label: 'Material', value: p.material),
                        _SpecRow(
                          label: 'Manufacturer',
                          value: p.manufacturerName,
                        ),
                        _SpecRow(label: 'Billing Unit', value: p.unit),
                      ],
                    ),
                  ),
                );

                final detailsAndForm = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Product Overview',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.description.isEmpty
                                  ? 'No additional description provided by the supplier.'
                                  : p.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (canEnquire) ...[
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Request for Quotation',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Send your required quantity and specifications directly to ${p.manufacturerName}.',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _quantityController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Quantity (${p.unit})',
                                  prefixIcon: const Icon(
                                    Icons.straighten_rounded,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _messageController,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Notes or shade requirements',
                                  alignLabelWithHint: true,
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xFFB91C1C),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _submitting ? null : _submitEnquiry,
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: Text(
                                  _submitting ? 'Sending...' : 'Send Enquiry',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: previewCard),
                      const SizedBox(width: 16),
                      Expanded(flex: 6, child: detailsAndForm),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    previewCard,
                    const SizedBox(height: 16),
                    detailsAndForm,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
