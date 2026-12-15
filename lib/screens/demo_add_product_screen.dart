import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/demo_data_service.dart';

class DemoAddProductScreen extends StatefulWidget {
  final FabricProduct? product;
  const DemoAddProductScreen({super.key, this.product});
  @override State<DemoAddProductScreen> createState() => _DemoAddProductScreenState();
}
class _DemoAddProductScreenState extends State<DemoAddProductScreen> {
  late final name = TextEditingController(text: widget.product?.name ?? '');
  late final description = TextEditingController(text: widget.product?.description ?? '');
  late final category = TextEditingController(text: widget.product?.category ?? 'Cotton');
  late final material = TextEditingController(text: widget.product?.material ?? '');
  late final price = TextEditingController(text: widget.product?.price ?? '');
  late final unit = TextEditingController(text: widget.product?.unit ?? 'meter');
  String? error;

  @override
  void dispose() { name.dispose(); description.dispose(); category.dispose(); material.dispose(); price.dispose(); unit.dispose(); super.dispose(); }

  void save() {
    if ([name, category, material, price, unit].any((c) => c.text.trim().isEmpty) ||
        double.tryParse(price.text.trim()) == null) {
      setState(() => error = 'Complete all required fields and enter a valid price.');
      return;
    }
    final data = DemoDataService.instance;
    final values = {
      'name': name.text.trim(), 'description': description.text.trim(),
      'category': category.text.trim(), 'material': material.text.trim(),
      'price': price.text.trim(), 'unit': unit.text.trim(),
    };
    if (widget.product == null) {
      data.addProduct(name: values['name']!, description: values['description']!,
        category: values['category']!, material: values['material']!,
        price: values['price']!, unit: values['unit']!);
    } else {
      data.updateProduct(widget.product!, name: values['name']!, description: values['description']!,
        category: values['category']!, material: values['material']!,
        price: values['price']!, unit: values['unit']!);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.product == null ? 'Add demo fabric' : 'Edit demo fabric')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('DEMO MODE · This listing is not sent to Laravel.', style: TextStyle(color: Color(0xFF8A5A00), fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      for (final item in <MapEntry<String,TextEditingController>>[
        MapEntry('Product name *', name), MapEntry('Description', description),
        MapEntry('Category *', category), MapEntry('Material *', material),
        MapEntry('Price (INR) *', price), MapEntry('Unit *', unit),
      ]) Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(
        controller: item.value, maxLines: item.key == 'Description' ? 3 : 1,
        decoration: InputDecoration(labelText: item.key, border: const OutlineInputBorder()))),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
      FilledButton(onPressed: save, child: const Text('Save locally')),
    ]),
  );
}
