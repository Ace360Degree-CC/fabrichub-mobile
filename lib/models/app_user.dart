class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;

  const AppUser({required this.id, required this.name, required this.email, required this.role});

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: int.tryParse('${json['id']}') ?? 0,
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
    role: '${json['role'] ?? 'customer'}',
  );
}
