import 'package:flutter/material.dart';
import '../services/demo_data_service.dart';

class DemoEnquiriesScreen extends StatefulWidget {
  final String role;
  const DemoEnquiriesScreen({super.key, required this.role});
  @override State<DemoEnquiriesScreen> createState() => _DemoEnquiriesScreenState();
}
class _DemoEnquiriesScreenState extends State<DemoEnquiriesScreen> {
  final data = DemoDataService.instance;
  @override
  Widget build(BuildContext context) {
    final items = data.enquiriesForRole(widget.role);
    return Scaffold(appBar: AppBar(title: const Text('Demo enquiries')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        const Text('DEMO MODE · Enquiries are stored in memory only.',
          style: TextStyle(color: Color(0xFF8A5A00), fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (items.isEmpty) const Text('No enquiries yet.'),
        ...items.map((e) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${e['productName']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('Quantity: ${e['quantity']} ${e['unit']}'),
            Text('Customer: ${e['customer']}'),
            Text('Manufacturer: ${e['manufacturer']}'),
            if ('${e['message']}'.isNotEmpty) Text('Message: ${e['message']}'),
            Text('Status: ${e['status']}'),
            if (widget.role == 'manufacturer') Wrap(spacing: 6, children: [
              TextButton(onPressed: () => setState(() => data.updateEnquiryStatus(e['id'] as int, 'contacted')), child: const Text('Contacted')),
              TextButton(onPressed: () => setState(() => data.updateEnquiryStatus(e['id'] as int, 'quoted')), child: const Text('Quoted')),
              TextButton(onPressed: () => setState(() => data.updateEnquiryStatus(e['id'] as int, 'closed')), child: const Text('Close')),
            ]),
          ],
        )))),
      ]),
    );
  }
}
