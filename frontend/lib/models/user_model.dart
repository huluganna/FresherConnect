class User {
  final int id;
  final String name;
  final String email;
  final String college;
  final String branch;
  final int graduationYear;
  final String role; // 'student' or 'admin'

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.college,
    required this.branch,
    required this.graduationYear,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      college: json['college'] ?? '',
      branch: json['branch'] ?? '',
      graduationYear: json['graduation_year'] is int
          ? json['graduation_year']
          : int.tryParse(json['graduation_year']?.toString() ?? '') ?? 2026,
      role: json['role'] ?? 'student',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'college': college,
      'branch': branch,
      'graduation_year': graduationYear,
      'role': role,
    };
  }
}
