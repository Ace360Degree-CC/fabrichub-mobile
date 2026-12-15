import '../models/product.dart';
import 'api_client.dart';
List<FabricProduct> _list(dynamic data) {
  dynamic items = data;
  if (data is Map) items = data['data'] ?? data['products'] ?? [];
  if (items is Map && items['data'] is List) items = items['data'];
  return (items as List).map((e) => FabricProduct.fromJson(Map<String, dynamic>.from(e))).toList();
}
class ProductService {
  static Future<List<FabricProduct>> browse({String q = '', String category = ''}) async {
    final params = <String,String>{}; if (q.trim().isNotEmpty) params['q'] = q.trim(); if (category.isNotEmpty) params['category'] = category;
    return _list(await ApiClient.get('/products', query: params));
  }
  static Future<List<FabricProduct>> mine() async => _list(await ApiClient.get('/manufacturer/products'));
  static Future<List<FabricProduct>> pending() async => _list(await ApiClient.get('/admin/products/pending'));
  static Future<List<FabricProduct>> allAdmin() async => _list(await ApiClient.get('/admin/products'));
  static Future<void> create(Map<String,dynamic> p) async { await ApiClient.post('/manufacturer/products', p); }
  static Future<void> update(int id, Map<String,dynamic> p) async { await ApiClient.put('/manufacturer/products/$id', p); }
  static Future<void> moderate(int id, String action) async { await ApiClient.post('/admin/products/$id/moderate', {'action':action}); }
}
