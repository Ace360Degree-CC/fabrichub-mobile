import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import 'login_screen.dart';
import 'add_product_screen.dart';
import 'admin_review_screen.dart';
import 'product_detail_screen.dart';
import 'enquiries_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  AppUser? user;
  List<FabricProduct> products = [];
  bool loading = true;
  String? error;
  final search = TextEditingController();
  String category = 'All';
  final categories = ['All','Cotton','Silk','Linen','Rayon','Denim','Other'];

  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final me = await ApiClient.get('/me');
      user = AppUser.fromJson(Map<String,dynamic>.from(me['user'] ?? me));
      await loadProducts();
    } catch(e) { error = e.toString().replaceFirst('Exception: ', ''); }
    if(mounted) setState(() => loading = false);
  }
  Future<void> loadProducts() async {
    final role = user?.role ?? 'customer';
    if(role == 'manufacturer') products = await ProductService.mine();
    else if(role == 'admin') products = await ProductService.allAdmin();
    else products = await ProductService.browse(q: search.text, category: category == 'All' ? '' : category);
  }
  Future<void> applySearch() async {
    setState(() => loading = true);
    try { await loadProducts(); } catch(e) { error = e.toString(); }
    if(mounted) setState(() => loading = false);
  }
  Future<void> signOut() async {
    await AuthService.logout();
    if(!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }
  @override Widget build(BuildContext context) {
    final role = user?.role ?? 'customer';
    final title = role == 'admin' ? 'Marketplace management' : role == 'manufacturer' ? 'My fabric listings' : 'Explore fabrics';
    return Scaffold(
      appBar: AppBar(title: const Text('FabricHub'), actions: [
        IconButton(tooltip: 'Enquiries', onPressed: user == null ? null : () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => EnquiriesScreen(role: role))), icon: const Icon(Icons.mail_outline)),
        IconButton(onPressed: load, icon: const Icon(Icons.refresh)),
        IconButton(onPressed: signOut, icon: const Icon(Icons.logout)),
      ]),
      floatingActionButton: role == 'manufacturer' ? FloatingActionButton.extended(
        onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductScreen())); load(); },
        icon: const Icon(Icons.add), label: const Text('Add fabric')) : null,
      body: RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Hello${user == null ? '' : ', ${user!.name}'}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.black54)),
        if(role == 'customer') ...[
          const SizedBox(height: 16),
          TextField(controller: search, onSubmitted: (_) => applySearch(),
            decoration: InputDecoration(hintText: 'Search fabric, category, material', prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(onPressed: applySearch, icon: const Icon(Icons.arrow_forward)), border: const OutlineInputBorder())),
          const SizedBox(height: 10),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: categories.map((c) =>
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c), selected: category == c,
              onSelected: (_) { setState(() => category = c); applySearch(); }))).toList())),
        ],
        if(role == 'admin') ...[
          const SizedBox(height: 12),
          FilledButton.tonalIcon(onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReviewScreen())); load();
          }, icon: const Icon(Icons.fact_check), label: const Text('Review pending products')),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        if(loading) const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator())),
        if(error != null) Text(error!, style: const TextStyle(color: Colors.red)),
        if(!loading && error == null && products.isEmpty) const Padding(padding: EdgeInsets.all(28),
          child: Text('No products found.', textAlign: TextAlign.center)),
        ...products.map((p) => Column(children: [
          ProductCard(product: p, onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)))),
          if(role == 'manufacturer') Align(alignment: Alignment.centerRight, child: TextButton.icon(
            onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductScreen(product: p))); load(); },
            icon: const Icon(Icons.edit), label: const Text('Edit listing'))),
        ])),
      ])),
    );
  }
}
