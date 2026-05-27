class Reaccion {
  final int userId;
  final String username;
  final int reaccionId;
  final String descripcion;

  Reaccion({
    required this.userId,
    required this.username,
    required this.reaccionId,
    required this.descripcion,
  });

  factory Reaccion.fromJson(Map<String, dynamic> json) {
    return Reaccion(
      userId: json['userId'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      reaccionId: json['reaccionId'] as int? ?? 0,
      descripcion: json['descripcion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'reaccionId': reaccionId,
      'descripcion': descripcion,
    };
  }

  @override
  String toString() {
    return 'Reaccion(userId: $userId, username: $username, reaccionId: $reaccionId, descripcion: $descripcion)';
  }
}
