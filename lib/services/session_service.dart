import '../models/app_user.dart';

class SessionService {
  static const Map<String, AppUser> _profiles = {
    'customer': AppUser(
      id: 101,
      name: 'Aarav Mehta',
      email: 'aarav@studioapparel.in',
      role: 'customer',
      organization: 'Studio Apparel',
    ),
    'manufacturer': AppUser(
      id: 202,
      name: 'Meera Textiles',
      email: 'orders@meeratextiles.in',
      role: 'manufacturer',
      organization: 'Meera Textiles Mill',
    ),
    'admin': AppUser(
      id: 303,
      name: 'FabricHub Operations',
      email: 'ops@fabrichub.in',
      role: 'admin',
      organization: 'FabricHub Moderation',
    ),
  };

  static AppUser userForRole(String role) =>
      _profiles[role] ?? _profiles['customer']!;
}
