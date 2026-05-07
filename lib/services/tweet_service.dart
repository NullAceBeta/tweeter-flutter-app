import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/tweet.dart';
import '../models/tweet_response.dart';

/// Singleton service for managing REST API calls to the tweets endpoint
/// Implements the Singleton pattern to ensure only one instance exists
class TweetService {
  static final TweetService _instance = TweetService._internal();

  final String baseUrl = 'https://springboot-tweeter.onrender.com/api';
  late http.Client _httpClient;

  // Private constructor
  TweetService._internal() {
    _httpClient = http.Client();
  }

  /// Factory constructor that always returns the same instance
  factory TweetService() {
    return _instance;
  }

  /// Get the singleton instance
  static TweetService getInstance() {
    return _instance;
  }

  /// Fetch all tweets from the API
  Future<List<Tweet>> fetchTweets() async {
    try {
      final response = await _httpClient.get(
        Uri.parse('$baseUrl/tweets'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        final tweetResponse = TweetResponse.fromJson(jsonData);
        return tweetResponse.content;
      } else {
        throw Exception(
          'Failed to load tweets. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching tweets: $e');
    }
  }

  /// Create a new tweet
  Future<void> createTweet(String tweet) async {
    try {
      final response = await _httpClient.post(
        Uri.parse('$baseUrl/tweets'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'tweet': tweet}),
      );

      // Spring Boot suele devolver 200 OK o 201 Created al guardar
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create tweet. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating tweet: $e');
    }
  }

  /// Delete a tweet by ID
  Future<void> deleteTweet(int id) async {
    try {
      final response = await _httpClient.delete(
        Uri.parse('$baseUrl/tweets/$id'),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete tweet. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting tweet: $e');
    }
  }

  /// Close the HTTP client (cleanup)
  void dispose() {
    _httpClient.close();
  }
}
