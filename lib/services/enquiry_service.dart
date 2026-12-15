import 'api_client.dart';

class EnquiryService {
  static Future<List<Map<String,dynamic>>> mine() async {
    final data = await ApiClient.get('/enquiries');
    final list = data is Map ? (data['data'] is Map ? data['data']['data'] : data['data']) : data;
    return (list as List).map((e) => Map<String,dynamic>.from(e)).toList();
  }
  static Future<void> send(int productId, double quantity, String unit, String message) async {
    await ApiClient.post('/products/$productId/enquiries', {
      'quantity': quantity, 'unit': unit, 'message': message,
    });
  }
  static Future<void> updateStatus(int id, String status) async {
    await ApiClient.put('/manufacturer/enquiries/$id/status', {'status':status});
  }
  static Future<List<Map<String,dynamic>>> adminAll() async {
    final data = await ApiClient.get('/admin/enquiries');
    final list = data is Map ? (data['data'] is Map ? data['data']['data'] : data['data']) : data;
    return (list as List).map((e) => Map<String,dynamic>.from(e)).toList();
  }
}
