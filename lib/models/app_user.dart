class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final String organization;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.organization,
  });

  String get roleLabel {
    switch (role) {
      case 'manufacturer':
        return 'Manufacturer';
      case 'admin':
        return 'Administrator';
      default:
        return 'Buyer';
    }
  }
}
