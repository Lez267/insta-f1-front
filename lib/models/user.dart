class User {
  final int? id;
  final String username;
  final String? email;
  final List<String> roles;

  User({
    this.id,
    required this.username,
    this.email,
    required this.roles,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final username = json['username'];
    final email = json['email'];
    final rolesList = json['roles'] as List<dynamic>? ?? [];
    final roles = rolesList.map((r) => r.toString()).toList();
    
    return User(
      id: id is int ? id : (id is String ? int.tryParse(id) : null),
      username: username is String ? username : username?.toString() ?? '',
      email: email is String ? email : email?.toString(),
      roles: roles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'roles': roles,
    };
  }
}
