import '../models/app_user.dart';

/// Demo identity is deliberately separate from AuthService and Sanctum.
class DemoAuthService {
  static AppUser userForRole(String role) {
    final values = {
      'customer': [101, 'Aarav Customer', 'customer.demo@fabrichub.test'],
      'manufacturer': [202, 'Meera Textiles', 'manufacturer.demo@fabrichub.test'],
      'admin': [303, 'FabricHub Admin', 'admin.demo@fabrichub.test'],
    };
    final value = values[role]!;
    return AppUser(id: value[0] as int, name: value[1] as String,
      email: value[2] as String, role: role);
  }
}
