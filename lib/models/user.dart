class User {
  final String id;
  final String fullName;
  final String email;
  final String role; // display name of the role (system roles keep enum names)
  final String? roleId;
  final String? scope; // ORGANIZATION | MANAGED | ASSIGNED (on /me and login)
  final Set<String> permissions; // permission codes (on /me and login)
  final String organizationName;
  final bool active;

  /// P3-2 (D24): the current password was chosen by an admin — the app must
  /// force a password change before anything else.
  final bool mustChangePassword;

  /// P4-1 (D30): API-relative avatar path, null = initials fallback.
  final String? avatarUrl;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.roleId,
    this.scope,
    this.permissions = const {},
    required this.organizationName,
    required this.active,
    this.mustChangePassword = false,
    this.avatarUrl,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      roleId: json['roleId'],
      scope: json['scope'],
      permissions: ((json['permissions'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet(),
      organizationName: json['organizationName'] ?? '',
      active: json['active'] ?? true,
      mustChangePassword: json['mustChangePassword'] ?? false,
      avatarUrl: json['avatarUrl'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role,
      'roleId': roleId,
      'scope': scope,
      'permissions': permissions.toList(),
      'organizationName': organizationName,
      'active': active,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  /// Compact assignee shape (task/member lists carry only id + name + email).
  factory User.simpleFromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      roleId: json['roleId'],
      organizationName: '',
      active: json['active'] ?? true,
      avatarUrl: json['avatarUrl'],
    );
  }
}
