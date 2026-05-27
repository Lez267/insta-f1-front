import 'user.dart';

class Comentario {
  final int id;
  final String contenido;
  final String? imagenUrl;
  final DateTime fechaComentario;
  final int publicacionId;
  final User? user;

  Comentario({
    required this.id,
    required this.contenido,
    this.imagenUrl,
    required this.fechaComentario,
    required this.publicacionId,
    this.user,
  });

  factory Comentario.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final idInt = rawId is int ? rawId : (rawId is String ? int.tryParse(rawId) ?? 0 : 0);

    final rawPubId = json['publicacionId'];
    final pubIdInt = rawPubId is int ? rawPubId : (rawPubId is String ? int.tryParse(rawPubId) ?? 0 : 0);

    final dateStr = json['fechaComentario'] as String?;
    final date = dateStr != null ? DateTime.tryParse(dateStr) ?? DateTime.now() : DateTime.now();

    return Comentario(
      id: idInt,
      contenido: json['contenido'] as String? ?? '',
      imagenUrl: json['imagenUrl'] as String?,
      fechaComentario: date,
      publicacionId: pubIdInt,
      user: json['user'] != null ? User.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contenido': contenido,
      'imagenUrl': imagenUrl,
      'fechaComentario': fechaComentario.toIso8601String(),
      'publicacionId': publicacionId,
      'user': user?.toJson(),
    };
  }

  @override
  String toString() {
    return 'Comentario(id: $id, contenido: $contenido, user: ${user?.username})';
  }
}
