import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';

class AdminReviewScreen extends StatefulWidget {
  const AdminReviewScreen({super.key});
  @override State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}
class _AdminReviewScreenState extends State<AdminReviewScreen> {
  List<FabricProduct> items = [];
  bool loading = true;
  String? error;
  @override void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    setState(() { loading = true; error = null; });
    try { items = await ProductService.pending(); } catch (e) { error = e.toString(); }
    if (mounted) setState(() => loading = false);
  }
  Future<void> moderate(FabricProduct p, String action) async {
    try { await ProductService.moderate(p.id, action); await refresh(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Product moderation')),
    body: loading ? const Center(child: CircularProgressIndicator()) :
      error != null ? Center(child: Text(error!)) :
      RefreshIndicator(onRefresh: refresh, child: ListView(padding: const EdgeInsets.all(16), children: [
        if (items.isEmpty) const Text('No pending products.'),
        ...items.map((p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ProductCard(product: p),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => moderate(p, 'reject'), child: const Text('Reject'))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton(onPressed: () => moderate(p, 'approve'), child: const Text('Approve'))),
          ]),
          const SizedBox(height: 12),
        ])),
      ])),
  );
}
