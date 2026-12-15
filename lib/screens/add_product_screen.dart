import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/marketplace_service.dart';
import '../theme/app_theme.dart';
import '../widgets/fabric_artwork.dart';

class AddProductScreen extends StatefulWidget {
  final String manufacturerName;
  final FabricProduct? product;

  const AddProductScreen({
    super.key,
    required this.manufacturerName,
    this.product,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const _categories = ['Cotton', 'Silk', 'Linen', 'Rayon', 'Denim', 'Other'];
  static const _units = ['meter', 'yard', 'kg', 'piece'];

  late final _nameController =
      TextEditingController(text: widget.product?.name ?? '');
  late final _descriptionController =
      TextEditingController(text: widget.product?.description ?? '');
  late final _materialController =
      TextEditingController(text: widget.product?.material ?? '');
  late final _priceController =
      TextEditingController(text: widget.product?.price ?? '');

  late String _category = _categories.contains(widget.product?.category)
      ? widget.product!.category
      : 'Cotton';
  late String _unit = _units.contains(widget.product?.unit)
      ? widget.product!.unit
      : 'meter';

  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _materialController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final material = _materialController.text.trim();
    final priceText = _priceController.text.trim();

    if (name.isEmpty ||
        material.isEmpty ||
        double.tryParse(priceText) == null ||
        double.parse(priceText) <= 0) {
      setState(() {
        _error = 'Please complete all required fields with a valid price.';
      });
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });

    final marketplace = MarketplaceService.instance;
    if (widget.product == null) {
      await marketplace.addProduct(
        name: name,
        description: _descriptionController.text.trim(),
        category: _category,
        material: material,
        price: priceText,
        unit: _unit,
        manufacturerName: widget.manufacturerName,
      );
    } else {
      await marketplace.updateProduct(
        widget.product!,
        name: name,
        description: _descriptionController.text.trim(),
        category: _category,
        material: material,
        price: priceText,
        unit: _unit,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.product == null
              ? 'Fabric listing submitted for approval.'
              : 'Fabric listing updated and queued for review.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Fabric Listing' : 'New Fabric Listing'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        FabricArtwork(category: _category, size: 68),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit
                                    ? 'Update Product Details'
                                    : 'Publish to Marketplace',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Listings go live on the catalog once verified by operations.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name *',
                        hintText: 'e.g., 60s Combed Poplin Cotton',
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category *'),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _materialController,
                      decoration: const InputDecoration(
                        labelText: 'Material Composition *',
                        hintText: 'e.g., 100% Organic Cotton',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Price (INR) *',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            initialValue: _unit,
                            decoration: const InputDecoration(labelText: 'Unit *'),
                            items: _units
                                .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _unit = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                        hintText: 'GSM, weave type, finish, and recommended uses',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                      label: Text(
                        _saving
                            ? 'Saving...'
                            : isEdit
                                ? 'Save Changes'
                                : 'Submit Listing',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
