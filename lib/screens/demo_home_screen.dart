import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/demo_data_service.dart';
import '../widgets/product_card.dart';
import 'role_selection_screen.dart';
import 'demo_add_product_screen.dart';
import 'demo_product_detail_screen.dart';
import 'demo_enquiries_screen.dart';

class DemoHomeScreen extends StatefulWidget {
  final AppUser user;
  const DemoHomeScreen({super.key, required this.user});
  @override State<DemoHomeScreen> createState() => _DemoHomeScreenState();
}

class _DemoHomeScreenState extends State<DemoHomeScreen> {
  final data = DemoDataService.instance;
  final search = TextEditingController();
  String category = 'All';
  bool showAllAdmin = false;

  String get role => widget.user.role;
  List<FabricProduct> get visibleProducts {
    if (role == 'customer') return data.searchProducts(query: search.text, category: category);
    if (role == 'manufacturer') return data.manufacturerProducts();
    return showAllAdmin ? data.products : data.pendingProducts;
  }

  void refresh() => setState(() {});
  void exitDemo() => Navigator.pushAndRemoveUntil(context,
    MaterialPageRoute(builder: (_) => const RoleSelectionScreen()), (_) => false);

  @override
  Widget build(BuildContext context) {
    final title = role == 'customer' ? 'Explore fabrics' : role == 'manufacturer' ? 'My listings' : 'Marketplace moderation';
    return Scaffold(
      appBar: AppBar(
        title: const Text('FabricHub'),
        actions: [
          IconButton(tooltip: 'Enquiries', onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => DemoEnquiriesScreen(role: role)));
            refresh();
          }, icon: const Icon(Icons.mail_outline)),
          PopupMenuButton<String>(
            onSelected: (v) { if (v == 'exit') exitDemo(); },
            itemBuilder: (_) => const [PopupMenuItem(value: 'exit', child: Text('Switch role / Exit demo'))],
          ),
        ],
      ),
      floatingActionButton: role == 'manufacturer' ? FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const DemoAddProductScreen()));
          refresh();
        }, icon: const Icon(Icons.add), label: const Text('Add fabric'),
      ) : null,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(color: const Color(0xFFFFF1CC), borderRadius: BorderRadius.circular(10)),
          child: const Row(children: [
            Icon(Icons.science_outlined, color: Color(0xFF8A5A00), size: 18),
            SizedBox(width: 8),
            Text('DEMO MODE — changes are stored locally only',
              style: TextStyle(color: Color(0xFF8A5A00), fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 18),
        Text('Hello, ${widget.user.name}', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 15),
        if (role == 'customer') ...[
          TextField(controller: search, onChanged: (_) => refresh(),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search fabrics, material or seller', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            for (final c in ['All','Cotton','Silk','Linen','Rayon'])
              Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
                label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c))),
          ])),
        ],
        if (role == 'admin') ...[
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Pending')),
              ButtonSegment(value: true, label: Text('All products')),
            ],
            selected: {showAllAdmin},
            onSelectionChanged: (v) => setState(() => showAllAdmin = v.first),
          ),
          const SizedBox(height: 10),
        ],
        if (role == 'manufacturer') ...[
          _summaryCard('My active listings', '${data.manufacturerProducts().where((p) => p.status == 'approved').length}', Icons.inventory_2_outlined),
          const SizedBox(height: 8),
        ],
        if (role == 'admin') ...[
          _summaryCard('Pending approval', '${data.pendingProducts.length}', Icons.pending_actions),
          const SizedBox(height: 8),
        ],
        if (visibleProducts.isEmpty)
          const Padding(padding: EdgeInsets.all(30), child: Text('No products to display.', textAlign: TextAlign.center)),
        ...visibleProducts.map((p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ProductCard(product: p, onTap: role == 'customer'
            ? () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => DemoProductDetailScreen(product: p))); refresh(); }
            : null),
          if (role == 'manufacturer')
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              _statusChip(p.status),
              TextButton.icon(onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => DemoAddProductScreen(product: p)));
                refresh();
              }, icon: const Icon(Icons.edit), label: const Text('Edit')),
            ]),
          if (role == 'admin' && p.status == 'pending')
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => setState(() => data.moderate(p.id, 'reject')), child: const Text('Reject'))),
              const SizedBox(width: 9),
              Expanded(child: FilledButton(onPressed: () => setState(() => data.moderate(p.id, 'approve')), child: const Text('Approve'))),
            ]),
          const SizedBox(height: 9),
        ])),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => DemoEnquiriesScreen(role: role)));
          refresh();
        }, icon: const Icon(Icons.mark_email_unread_outlined), label: const Text('View enquiries')),
      ]),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon) => Card(child: Padding(
    padding: const EdgeInsets.all(14), child: Row(children: [
      Icon(icon, color: const Color(0xFF6B4EFF), size: 28), const SizedBox(width: 12),
      Expanded(child: Text(label)), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    ]),
  ));

  Widget _statusChip(String status) {
    final color = status == 'approved' ? Colors.green : status == 'rejected' ? Colors.red : Colors.orange;
    return Chip(label: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, color: color)),
      backgroundColor: color.withOpacity(.10), side: BorderSide.none, visualDensity: VisualDensity.compact);
  }
}
