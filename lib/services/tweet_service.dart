import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/tweet.dart';
import '../models/tweet_response.dart';
import '../models/comentario.dart';
import '../repositories/tweet_repository.dart';
import 'auth_service.dart';

class TweetService implements ITweetRepository {
  static final TweetService _instance = TweetService._internal();

  final String baseUrl = 'https://instaf1-api-latest.onrender.com/api';
  late http.Client _httpClient;
  late AuthService _authService;

  TweetService._internal() {
    _httpClient = http.Client();
    _authService = AuthService();
  }

  factory TweetService() {
    return _instance;
  }

  static TweetService getInstance() {
    return _instance;
  }

  Map<String, String> _getHeaders() {
    final token = _authService.getToken();
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  @override
  Future<List<Tweet>> fetchTweets() async {
    try {
      await _authService.init();

      // Query all publications, sorting by date descending so the newest posts show up first
      final response = await _httpClient.get(
        Uri.parse('$baseUrl/publicaciones/all?sort=fechaPublicacion,desc'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        return _parseGetTweetsResponse(response.body);
      } else {
        throw Exception(
          'Failed to load tweets. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching tweets: $e');
    }
  }

  @override
  Future<Tweet> createTweet(String content) async {
    return createTweetWithMetadata(content: content);
  }

  @override
  Future<Tweet> createTweetWithMetadata({
    required String content,
    String? imagenUrl,
    String? escuderia,
    String? piloto,
  }) async {
    try {
      if (content.isEmpty) {
        throw Exception('Tweet content cannot be empty');
      }

      await _authService.init();

      final response = await _httpClient.post(
        Uri.parse('$baseUrl/publicaciones/create'),
        headers: _getHeaders(),
        body: jsonEncode({
          'contenido': content,
          'imagenUrl': imagenUrl,
          'escuderia': escuderia,
          'piloto': piloto,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return _parseTweetResponse(response.body);
      } else {
        throw Exception(
          'Failed to create tweet. Status code: ${response.statusCode}. ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error creating tweet: $e');
    }
  }

  @override
  Future<void> deleteTweet(int id) async {
    try {
      await _authService.init();

      final response = await _httpClient.delete(
        Uri.parse('$baseUrl/publicaciones/$id'),
        headers: _getHeaders(),
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception(
          'Failed to delete tweet. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting tweet: $e');
    }
  }

  @override
  Future<void> toggleReaction(int publicacionId, int reaccionId) async {
    try {
      await _authService.init();

      final response = await _httpClient.post(
        Uri.parse('$baseUrl/reacciones/create'),
        headers: _getHeaders(),
        body: jsonEncode({
          'publicacionId': publicacionId,
          'reaccionId': reaccionId,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to toggle reaction. Status code: ${response.statusCode}. ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error toggling reaction: $e');
    }
  }

  @override
  Future<List<Comentario>> fetchComments(int publicacionId) async {
    try {
      await _authService.init();

      final response = await _httpClient.get(
        Uri.parse('$baseUrl/comentarios/publicacion/$publicacionId'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as List<dynamic>;
        return jsonData
            .map((c) => Comentario.fromJson(c as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Failed to load comments. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching comments: $e');
    }
  }

  @override
  Future<Comentario> createComment(int publicacionId, String contenido) async {
    try {
      if (contenido.isEmpty) {
        throw Exception('Comment content cannot be empty');
      }

      await _authService.init();

      final response = await _httpClient.post(
        Uri.parse('$baseUrl/comentarios/create'),
        headers: _getHeaders(),
        body: jsonEncode({
          'publicacionId': publicacionId,
          'contenido': contenido,
          'imagenUrl': null,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        return Comentario.fromJson(jsonData as Map<String, dynamic>);
      } else {
        throw Exception(
          'Failed to create comment. Status code: ${response.statusCode}. ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error creating comment: $e');
    }
  }

  @override
  Future<void> deleteComment(int comentarioId) async {
    try {
      await _authService.init();

      final response = await _httpClient.delete(
        Uri.parse('$baseUrl/comentarios/$comentarioId'),
        headers: _getHeaders(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Failed to delete comment. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting comment: $e');
    }
  }

  @override
  Future<String> uploadImage(List<int> bytes, String filename) async {
    try {
      await _authService.init();
      final token = _authService.getToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/imagenes/upload'),
      );

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        return jsonData['url'] as String;
      } else {
        throw Exception(
          'Failed to upload image. Status code: ${response.statusCode}. ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  List<Tweet> _parseGetTweetsResponse(String responseBody) {
    final jsonData = jsonDecode(responseBody);
    final jsonMap = Map<String, dynamic>.from(jsonData as Map);
    final tweetResponse = TweetResponse.fromJson(jsonMap);
    return tweetResponse.content;
  }

  Tweet _parseTweetResponse(String responseBody) {
    final jsonData = jsonDecode(responseBody);
    final jsonMap = Map<String, dynamic>.from(jsonData as Map);
    return Tweet.fromJson(jsonMap);
  }

  @override
  void dispose() {
    _httpClient.close();
  }
}