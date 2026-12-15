import '../models/product.dart';

/// In-memory demo data. No HTTP client, API token, or Laravel service is used here.
class DemoDataService {
  DemoDataService._();
  static final DemoDataService instance = DemoDataService._();

  int _nextProductId = 1005;
  int _nextEnquiryId = 5004;

  final List<FabricProduct> _products = [
    const FabricProduct(id: 1001, name: 'Premium Combed Cotton', description: 'Soft, breathable 60s combed cotton suitable for premium shirts and everyday apparel.', category: 'Cotton', material: '100% Cotton', price: '185', unit: 'meter', imageUrl: '', status: 'approved', manufacturerName: 'Meera Textiles'),
    const FabricProduct(id: 1002, name: 'Pure Mulberry Silk', description: 'Elegant mulberry silk with a smooth finish for occasion wear and premium garments.', category: 'Silk', material: 'Mulberry Silk', price: '1250', unit: 'meter', imageUrl: '', status: 'approved', manufacturerName: 'Kaveri Silk House'),
    const FabricProduct(id: 1003, name: 'Natural Linen Blend', description: 'Textured linen blend with a cool hand feel, suitable for summer collections.', category: 'Linen', material: 'Linen Blend', price: '420', unit: 'meter', imageUrl: '', status: 'approved', manufacturerName: 'Meera Textiles'),
    const FabricProduct(id: 1004, name: 'Printed Rayon', description: 'Lightweight printed rayon fabric for dresses, kurtas and casual apparel.', category: 'Rayon', material: 'Rayon', price: '210', unit: 'meter', imageUrl: '', status: 'pending', manufacturerName: 'Saffron Fabrics'),
  ];

  final List<Map<String, dynamic>> _enquiries = [
    {'id': 5001, 'productId': 1001, 'productName': 'Premium Combed Cotton', 'customer': 'Aarav Customer', 'manufacturer': 'Meera Textiles', 'quantity': 250, 'unit': 'meter', 'message': 'Please share your best wholesale price.', 'status': 'new'},
    {'id': 5002, 'productId': 1003, 'productName': 'Natural Linen Blend', 'customer': 'Riya Boutique', 'manufacturer': 'Meera Textiles', 'quantity': 80, 'unit': 'meter', 'message': 'Need delivery-ready stock details.', 'status': 'contacted'},
    {'id': 5003, 'productId': 1002, 'productName': 'Pure Mulberry Silk', 'customer': 'Aarav Customer', 'manufacturer': 'Kaveri Silk House', 'quantity': 25, 'unit': 'meter', 'message': 'Interested in a sample lot.', 'status': 'quoted'},
  ];

  List<FabricProduct> get products => List.unmodifiable(_products);
  List<FabricProduct> get approvedProducts => _products.where((p) => p.status == 'approved').toList();
  List<FabricProduct> get pendingProducts => _products.where((p) => p.status == 'pending').toList();

  List<FabricProduct> searchProducts({String query = '', String category = 'All'}) {
    final q = query.trim().toLowerCase();
    return approvedProducts.where((p) {
      final matchesQuery = q.isEmpty || '${p.name} ${p.category} ${p.material} ${p.manufacturerName}'.toLowerCase().contains(q);
      final matchesCategory = category == 'All' || p.category.toLowerCase() == category.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }

  List<FabricProduct> manufacturerProducts() =>
      _products.where((p) => p.manufacturerName == 'Meera Textiles').toList();

  List<FabricProduct> addProduct({
    required String name, required String description, required String category,
    required String material, required String price, required String unit,
  }) {
    _products.insert(0, FabricProduct(
      id: _nextProductId++, name: name, description: description,
      category: category, material: material, price: price, unit: unit,
      imageUrl: '', status: 'pending', manufacturerName: 'Meera Textiles',
    ));
    return manufacturerProducts();
  }

  void updateProduct(FabricProduct old, {
    required String name, required String description, required String category,
    required String material, required String price, required String unit,
  }) {
    final index = _products.indexWhere((p) => p.id == old.id);
    if (index < 0) return;
    _products[index] = FabricProduct(
      id: old.id, name: name, description: description, category: category,
      material: material, price: price, unit: unit, imageUrl: old.imageUrl,
      status: 'pending', manufacturerName: old.manufacturerName,
    );
  }

  void moderate(int id, String action) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final p = _products[index];
    _products[index] = FabricProduct(
      id: p.id, name: p.name, description: p.description, category: p.category,
      material: p.material, price: p.price, unit: p.unit, imageUrl: p.imageUrl,
      status: action == 'approve' ? 'approved' : 'rejected',
      manufacturerName: p.manufacturerName,
    );
  }

  void createEnquiry(FabricProduct product, double quantity, String message) {
    _enquiries.insert(0, {
      'id': _nextEnquiryId++, 'productId': product.id, 'productName': product.name,
      'customer': 'Aarav Customer', 'manufacturer': product.manufacturerName,
      'quantity': quantity, 'unit': product.unit, 'message': message, 'status': 'new',
    });
  }

  List<Map<String, dynamic>> enquiriesForRole(String role) {
    if (role == 'admin') return _enquiries.map((e) => Map<String,dynamic>.from(e)).toList();
    if (role == 'manufacturer') return _enquiries.where((e) => e['manufacturer'] == 'Meera Textiles')
      .map((e) => Map<String,dynamic>.from(e)).toList();
    return _enquiries.where((e) => e['customer'] == 'Aarav Customer')
      .map((e) => Map<String,dynamic>.from(e)).toList();
  }

  void updateEnquiryStatus(int id, String status) {
    final index = _enquiries.indexWhere((e) => e['id'] == id);
    if (index >= 0) _enquiries[index]['status'] = status;
  }
}
