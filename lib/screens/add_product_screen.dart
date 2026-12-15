import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  final FabricProduct? product;
  const AddProductScreen({super.key, this.product});
  @override State<AddProductScreen> createState() => _AddProductScreenState();
}
class _AddProductScreenState extends State<AddProductScreen> {
  late final name = TextEditingController(text: widget.product?.name ?? '');
  late final description = TextEditingController(text: widget.product?.description ?? '');
  late final category = TextEditingController(text: widget.product?.category ?? '');
  late final material = TextEditingController(text: widget.product?.material ?? '');
  late final price = TextEditingController(text: widget.product?.price ?? '');
  late final unit = TextEditingController(text: widget.product?.unit ?? 'meter');
  late final imageUrl = TextEditingController(text: widget.product?.imageUrl ?? '');
  bool loading = false;
  String? error;
  Future<void> save() async {
    setState(() { loading = true; error = null; });
    try {
      final payload = {'name': name.text.trim(), 'description': description.text.trim(),
        'category': category.text.trim(), 'material': material.text.trim(),
        'price': price.text.trim(), 'unit': unit.text.trim(), 'image_url': imageUrl.text.trim()};
      if (widget.product == null) {
        await ProductService.create(payload);
      } else {
        await ProductService.update(widget.product!.id, payload);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) { setState(() => error = e.toString()); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.product == null ? 'Add fabric' : 'Edit fabric')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      for (final entry in <MapEntry<String, TextEditingController>>[
        MapEntry('Product name', name), MapEntry('Description', description),
        MapEntry('Category', category), MapEntry('Material', material),
        MapEntry('Price (INR)', price), MapEntry('Unit (meter, yard, piece)', unit),
        MapEntry('Image URL (optional)', imageUrl)])
        Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(
          controller: entry.value, maxLines: entry.key == 'Description' ? 3 : 1,
          decoration: InputDecoration(labelText: entry.key, border: const OutlineInputBorder()))),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
      FilledButton(onPressed: loading ? null : save, child: Text(loading ? 'Saving…' : 'Save product')),
    ]),
  );
}
