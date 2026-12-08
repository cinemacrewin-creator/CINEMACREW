class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.craftId,
    this.isDemo = false,
    this.isAdmin = false,
  });

  final bool isAdmin;

  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String craftId;
  final bool isDemo;

  String get firstName => name.trim().split(' ').first;
}
