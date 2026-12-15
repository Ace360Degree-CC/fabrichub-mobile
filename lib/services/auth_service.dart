import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import 'api_client.dart';

class AuthService {
  static Future<AppUser> login(String email, String password) async {
    final data = await ApiClient.post('/login', {'email': email, 'password': password}, auth: false);
    final token = data['token']?.toString();
    if (token == null || token.isEmpty) throw Exception('Login response did not include an API token.');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_json', data['user'].toString());
    return AppUser.fromJson(Map<String, dynamic>.from(data['user']));
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('auth_token') ?? '').isNotEmpty;
  }

  static Future<void> logout() async {
    try { await ApiClient.post('/logout', {}); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_json');
  }
}
