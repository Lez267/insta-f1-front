import 'user.dart';
import 'reaccion.dart';

class Tweet {
  final int id;
  final String tweet; // Maps to contenido
  final String? imagenUrl;
  final String? escuderia;
  final String? piloto;
  final DateTime? fechaPublicacion;
  final User? postedBy;
  final List<Reaccion> reacciones;
  final int comentarioCount;

  Tweet({
    required this.id,
    required this.tweet,
    this.imagenUrl,
    this.escuderia,
    this.piloto,
    this.fechaPublicacion,
    this.postedBy,
    required this.reacciones,
    required this.comentarioCount,
  });

  factory Tweet.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final idInt = rawId is int ? rawId : (rawId is String ? int.tryParse(rawId) ?? 0 : 0);
    
    final dateStr = json['fechaPublicacion'] as String?;
    final date = dateStr != null ? DateTime.tryParse(dateStr) : null;

    final reactionsList = json['reacciones'] as List<dynamic>? ?? [];
    final reactions = reactionsList
        .map((r) => Reaccion.fromJson(r as Map<String, dynamic>))
        .toList();

    return Tweet(
      id: idInt,
      tweet: json['contenido'] ?? json['tweet'] ?? '',
      imagenUrl: json['imagenUrl'] as String?,
      escuderia: json['escuderia'] as String?,
      piloto: json['piloto'] as String?,
      fechaPublicacion: date,
      postedBy: json['postedBy'] != null ? User.fromJson(json['postedBy'] as Map<String, dynamic>) : null,
      reacciones: reactions,
      comentarioCount: json['comentarioCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contenido': tweet,
      'tweet': tweet,
      'imagenUrl': imagenUrl,
      'escuderia': escuderia,
      'piloto': piloto,
      'fechaPublicacion': fechaPublicacion?.toIso8601String(),
      'postedBy': postedBy?.toJson(),
      'reacciones': reacciones.map((r) => r.toJson()).toList(),
      'comentarioCount': comentarioCount,
    };
  }

  @override
  String toString() => 'Tweet(id: $id, tweet: $tweet, reactions: ${reacciones.length})';
}