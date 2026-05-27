import '../models/tweet.dart';
import '../models/comentario.dart';

/// Abstract interface for Twitter repository operations
/// Follows the Dependency Inversion Principle (DIP)
/// Allows for different implementations (HTTP, local cache, mock, etc.)
abstract class ITweetRepository {
  /// Fetch all tweets/publications
  Future<List<Tweet>> fetchTweets();

  /// Create a simple tweet (compatibility)
  Future<Tweet> createTweet(String content);

  /// Create an enriched tweet with F1 metadata
  Future<Tweet> createTweetWithMetadata({
    required String content,
    String? imagenUrl,
    String? escuderia,
    String? piloto,
  });

  /// Delete a tweet by ID
  Future<void> deleteTweet(int id);

  /// Toggle a reaction on a publication
  Future<void> toggleReaction(int publicacionId, int reaccionId);

  /// Fetch all comments for a publication
  Future<List<Comentario>> fetchComments(int publicacionId);

  /// Create a new comment on a publication
  Future<Comentario> createComment(int publicacionId, String contenido);

  /// Delete a comment by ID
  Future<void> deleteComment(int comentarioId);

  /// Upload an image to Cloudinary and return the secure URL
  Future<String> uploadImage(List<int> bytes, String filename);

  /// Cleanup resources
  void dispose();
}