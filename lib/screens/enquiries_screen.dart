import 'package:flutter/material.dart';
import '../services/enquiry_service.dart';

class EnquiriesScreen extends StatefulWidget {
  final String role;
  const EnquiriesScreen({super.key, required this.role});
  @override State<EnquiriesScreen> createState() => _EnquiriesScreenState();
}
class _EnquiriesScreenState extends State<EnquiriesScreen> {
  List<Map<String,dynamic>> items = [];
  bool loading = true;
  String? error;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try { items = widget.role == 'admin' ? await EnquiryService.adminAll() : await EnquiryService.mine(); }
    catch(e) { error = e.toString(); }
    if (mounted) setState(() => loading = false);
  }
  Future<void> status(int id, String value) async {
    try { await EnquiryService.updateStatus(id, value); await load(); }
    catch(e) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Enquiries')),
    body: loading ? const Center(child: CircularProgressIndicator()) :
      error != null ? Center(child: Text(error!)) :
      RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(14), children: [
        if(items.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No enquiries yet.', textAlign: TextAlign.center)),
        ...items.map((e) {
          final product = e['product'] is Map ? e['product']['name'] : 'Product';
          final customer = e['customer'] is Map ? e['customer']['name'] : '';
          final maker = e['manufacturer'] is Map ? e['manufacturer']['name'] : '';
          final id = int.tryParse('${e['id']}') ?? 0;
          return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$product', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Quantity: ${e['quantity']} ${e['unit'] ?? 'meter'}'),
              if(customer.isNotEmpty) Text('Customer: $customer'),
              if(maker.isNotEmpty) Text('Manufacturer: $maker'),
              Text('Status: ${e['status'] ?? 'new'}'),
              if(widget.role == 'manufacturer') Wrap(spacing: 8, children: [
                TextButton(onPressed: () => status(id, 'contacted'), child: const Text('Mark contacted')),
                TextButton(onPressed: () => status(id, 'quoted'), child: const Text('Mark quoted')),
                TextButton(onPressed: () => status(id, 'closed'), child: const Text('Close')),
              ]),
            ])));
        }),
      ])));
}
