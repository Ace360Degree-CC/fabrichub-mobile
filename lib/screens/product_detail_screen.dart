import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/enquiry_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final FabricProduct product;
  const ProductDetailScreen({super.key, required this.product});
  @override State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}
class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final qty = TextEditingController(text: '1');
  final message = TextEditingController();
  bool sending = false;
  Future<void> enquire() async {
    final value = double.tryParse(qty.text);
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid quantity.')));
      return;
    }
    setState(() => sending = true);
    try {
      await EnquiryService.send(widget.product.id, value, 'meter', message.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enquiry sent successfully.')));
      message.clear();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally { if (mounted) setState(() => sending = false); }
  }
  @override Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(appBar: AppBar(title: const Text('Fabric details')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(height: 190, decoration: BoxDecoration(color: const Color(0xFFECE8FF), borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.texture, size: 90, color: Color(0xFF6B4EFF))),
        const SizedBox(height: 18),
        Text(p.name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        Text('₹${p.price} / ${p.unit}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF6B4EFF))),
        const SizedBox(height: 12),
        _line('Category', p.category), _line('Material', p.material),
        _line('Manufacturer', p.manufacturerName), _line('Availability', p.status),
        const SizedBox(height: 12), const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
        Text(p.description.isEmpty ? 'No description provided.' : p.description),
        const Divider(height: 32),
        const Text('Send product enquiry / request for quotation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 10),
        TextField(controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Quantity (meters)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: message, maxLines: 3,
          decoration: const InputDecoration(labelText: 'Message to manufacturer', border: OutlineInputBorder())),
        const SizedBox(height: 14),
        FilledButton(onPressed: sending ? null : enquire, child: Text(sending ? 'Sending…' : 'Send enquiry')),
      ]));
  }
  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [SizedBox(width: 115, child: Text(label, style: const TextStyle(color: Colors.black54))),
      Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)))]));
}
