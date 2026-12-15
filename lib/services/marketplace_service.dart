import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import '../models/enquiry.dart';
import '../models/product.dart';

class MarketplaceService extends ChangeNotifier {
  MarketplaceService._();
  static final MarketplaceService instance = MarketplaceService._();

  static const _productsKey = 'fabrichub_products_v1';
  static const _enquiriesKey = 'fabrichub_enquiries_v1';

  bool _initialized = false;
  int _nextProductId = 1006;
  int _nextEnquiryId = 5004;

  final List<FabricProduct> _products = [
    const FabricProduct(
      id: 1001,
      name: 'Premium Combed Cotton',
      description:
          'Soft, breathable 60s combed cotton woven for tailored shirting and everyday apparel.',
      category: 'Cotton',
      material: '100% Combed Cotton',
      price: '185',
      unit: 'meter',
      imageUrl: '',
      status: 'approved',
      manufacturerName: 'Meera Textiles',
    ),
    const FabricProduct(
      id: 1002,
      name: 'Pure Mulberry Silk',
      description:
          'Lustrous Grade-A mulberry silk with a fluid drape crafted for occasion wear.',
      category: 'Silk',
      material: '100% Mulberry Silk',
      price: '1250',
      unit: 'meter',
      imageUrl: '',
      status: 'approved',
      manufacturerName: 'Kaveri Silk House',
    ),
    const FabricProduct(
      id: 1003,
      name: 'Natural Linen Blend',
      description:
          'Airy European flax linen blend with crisp texture ideal for summer collections.',
      category: 'Linen',
      material: '70% Linen · 30% Cotton',
      price: '420',
      unit: 'meter',
      imageUrl: '',
      status: 'approved',
      manufacturerName: 'Meera Textiles',
    ),
    const FabricProduct(
      id: 1004,
      name: 'Indigo Twill Denim',
      description:
          '12 oz rope-dyed indigo right-hand twill denim with clean selvedge finish.',
      category: 'Denim',
      material: '100% Ring-Spun Cotton',
      price: '365',
      unit: 'meter',
      imageUrl: '',
      status: 'approved',
      manufacturerName: 'Indigo Loom Works',
    ),
    const FabricProduct(
      id: 1005,
      name: 'Printed Viscose Rayon',
      description:
          'Lightweight breathable printed rayon suitable for dresses, kurtas, and resort wear.',
      category: 'Rayon',
      material: '100% Viscose Rayon',
      price: '210',
      unit: 'meter',
      imageUrl: '',
      status: 'pending',
      manufacturerName: 'Saffron Fabrics',
    ),
  ];

  final List<FabricEnquiry> _enquiries = [
    const FabricEnquiry(
      id: 5001,
      productId: 1001,
      productName: 'Premium Combed Cotton',
      category: 'Cotton',
      customerName: 'Aarav Mehta',
      manufacturerName: 'Meera Textiles',
      quantity: 250,
      unit: 'meter',
      message: 'Please share bulk roll pricing and dispatch lead time.',
      status: 'new',
    ),
    const FabricEnquiry(
      id: 5002,
      productId: 1003,
      productName: 'Natural Linen Blend',
      category: 'Linen',
      customerName: 'Riya Boutique',
      manufacturerName: 'Meera Textiles',
      quantity: 80,
      unit: 'meter',
      message: 'Need ready-to-ship ivory and sand shade card details.',
      status: 'contacted',
    ),
    const FabricEnquiry(
      id: 5003,
      productId: 1002,
      productName: 'Pure Mulberry Silk',
      category: 'Silk',
      customerName: 'Aarav Mehta',
      manufacturerName: 'Kaveri Silk House',
      quantity: 25,
      unit: 'meter',
      message: 'Interested in a sample lot before seasonal order.',
      status: 'quoted',
    ),
  ];

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedProducts = prefs.getString(_productsKey);
      if (savedProducts != null && savedProducts.isNotEmpty) {
        final decoded = jsonDecode(savedProducts) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _products
            ..clear()
            ..addAll(decoded.map((e) => FabricProduct.fromJson(Map<String, dynamic>.from(e))));
          final maxId = _products.fold<int>(1000, (m, p) => p.id > m ? p.id : m);
          _nextProductId = maxId + 1;
        }
      }
      final savedEnquiries = prefs.getString(_enquiriesKey);
      if (savedEnquiries != null && savedEnquiries.isNotEmpty) {
        final decoded = jsonDecode(savedEnquiries) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _enquiries
            ..clear()
            ..addAll(decoded.map((e) => FabricEnquiry.fromJson(Map<String, dynamic>.from(e))));
          final maxId = _enquiries.fold<int>(5000, (m, e) => e.id > m ? e.id : m);
          _nextEnquiryId = maxId + 1;
        }
      }
      notifyListeners();
    } catch (_) {
      // Keep default in-memory catalog if persistent storage is unavailable.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _productsKey,
        jsonEncode(_products.map((p) => p.toJson()).toList()),
      );
      await prefs.setString(
        _enquiriesKey,
        jsonEncode(_enquiries.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  List<FabricProduct> get products => List.unmodifiable(_products);
  List<FabricProduct> get approvedProducts =>
      _products.where((p) => p.status == 'approved').toList();
  List<FabricProduct> get pendingProducts =>
      _products.where((p) => p.status == 'pending').toList();

  List<FabricProduct> searchApprovedProducts({
    String query = '',
    String category = 'All',
  }) {
    final q = query.trim().toLowerCase();
    return approvedProducts.where((p) {
      final matchesQuery = q.isEmpty ||
          '${p.name} ${p.category} ${p.material} ${p.manufacturerName}'
              .toLowerCase()
              .contains(q);
      final matchesCategory =
          category == 'All' || p.category.toLowerCase() == category.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }

  List<FabricProduct> manufacturerProducts(String manufacturerName) =>
      _products.where((p) => p.manufacturerName == manufacturerName).toList();

  Future<void> addProduct({
    required String name,
    required String description,
    required String category,
    required String material,
    required String price,
    required String unit,
    required String manufacturerName,
  }) async {
    _products.insert(
      0,
      FabricProduct(
        id: _nextProductId++,
        name: name,
        description: description,
        category: category,
        material: material,
        price: price,
        unit: unit,
        imageUrl: '',
        status: 'pending',
        manufacturerName: manufacturerName,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateProduct(
    FabricProduct existing, {
    required String name,
    required String description,
    required String category,
    required String material,
    required String price,
    required String unit,
  }) async {
    final index = _products.indexWhere((p) => p.id == existing.id);
    if (index < 0) return;
    _products[index] = existing.copyWith(
      name: name,
      description: description,
      category: category,
      material: material,
      price: price,
      unit: unit,
      status: 'pending',
    );
    notifyListeners();
    await _persist();
  }

  Future<void> moderateProduct(int id, String action) async {
    final index = _products.indexWhere((p) => p.id == id);
    if (index < 0) return;
    _products[index] = _products[index].copyWith(
      status: action == 'approve' ? 'approved' : 'rejected',
    );
    notifyListeners();
    await _persist();
  }

  Future<void> createEnquiry({
    required FabricProduct product,
    required String customerName,
    required double quantity,
    required String message,
  }) async {
    _enquiries.insert(
      0,
      FabricEnquiry(
        id: _nextEnquiryId++,
        productId: product.id,
        productName: product.name,
        category: product.category,
        customerName: customerName,
        manufacturerName: product.manufacturerName,
        quantity: quantity,
        unit: product.unit,
        message: message,
        status: 'new',
      ),
    );
    notifyListeners();
    await _persist();
  }

  List<FabricEnquiry> enquiriesForUser(AppUser user) {
    if (user.role == 'admin') return List.unmodifiable(_enquiries);
    if (user.role == 'manufacturer') {
      return _enquiries.where((e) => e.manufacturerName == user.name).toList();
    }
    return _enquiries.where((e) => e.customerName == user.name).toList();
  }

  Future<void> updateEnquiryStatus(int id, String status) async {
    final index = _enquiries.indexWhere((e) => e.id == id);
    if (index < 0) return;
    _enquiries[index] = _enquiries[index].copyWith(status: status);
    notifyListeners();
    await _persist();
  }
}
