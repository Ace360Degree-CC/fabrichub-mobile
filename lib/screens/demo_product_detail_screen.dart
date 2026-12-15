import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/demo_data_service.dart';

class DemoProductDetailScreen extends StatefulWidget {
  final FabricProduct product;
  const DemoProductDetailScreen({super.key, required this.product});
  @override State<DemoProductDetailScreen> createState() => _DemoProductDetailScreenState();
}
class _DemoProductDetailScreenState extends State<DemoProductDetailScreen> {
  final quantity = TextEditingController(text: '1');
  final message = TextEditingController();
  String? error;

  @override
  void dispose() { quantity.dispose(); message.dispose(); super.dispose(); }

  void send() {
    final qty = double.tryParse(quantity.text);
    if (qty == null || qty <= 0) { setState(() => error = 'Enter a valid quantity.'); return; }
    DemoDataService.instance.createEnquiry(widget.product, qty, message.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo enquiry created locally.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(appBar: AppBar(title: const Text('Fabric details')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(height: 170, decoration: BoxDecoration(color: const Color(0xFFECE8FF), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.texture, size: 82, color: Color(0xFF6B4EFF))),
        const SizedBox(height: 16),
        const Text('DEMO MODE', style: TextStyle(color: Color(0xFF8A5A00), fontWeight: FontWeight.bold)),
        Text(p.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text('₹${p.price} / ${p.unit}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF6B4EFF))),
        const SizedBox(height: 12),
        Text('Category: ${p.category}'), Text('Material: ${p.material}'),
        Text('Manufacturer: ${p.manufacturerName}'), Text('Status: ${p.status}'),
        const SizedBox(height: 10), Text(p.description),
        const Divider(height: 30),
        const Text('Send product enquiry / request for quotation', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(controller: quantity, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: message, maxLines: 3,
          decoration: const InputDecoration(labelText: 'Message', border: OutlineInputBorder())),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 12),
        FilledButton(onPressed: send, child: const Text('Create demo enquiry')),
      ]),
    );
  }
}
