import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiClient {
  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (auth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${AppConfig.apiBaseUrl}$path').replace(queryParameters: query);

  static Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final response = await http.get(_uri(path, query), headers: await _headers())
        .timeout(AppConfig.requestTimeout);
    return _decode(response);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body, {bool auth = true}) async {
    final response = await http.post(_uri(path), headers: await _headers(auth: auth), body: jsonEncode(body))
        .timeout(AppConfig.requestTimeout);
    return _decode(response);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final response = await http.put(_uri(path), headers: await _headers(), body: jsonEncode(body))
        .timeout(AppConfig.requestTimeout);
    return _decode(response);
  }

  static dynamic _decode(http.Response response) {
    dynamic data;
    try { data = jsonDecode(response.body); } catch (_) { data = {'message': response.body}; }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map ? (data['message'] ?? 'Request failed (${response.statusCode})') : 'Request failed (${response.statusCode})';
      throw Exception(message.toString());
    }
    return data;
  }
}
