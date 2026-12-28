import 'dart:convert';
import 'package:http/http.dart' as http;

typedef PostJson = Map<String, dynamic>;

class PostService {
  final String baseUrl;
  final http.Client _client;

  PostService({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  Future<PostJson> updatePost({
    required int postId,
    required int userId,
    required String content,
  }) async {
    final uri = Uri.parse('$baseUrl/api/posts/$postId');
    final response = await _client.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'userId': userId, 'content': content}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as PostJson;
    }

    throw Exception(
      'Gönderi güncellenemedi (${response.statusCode}): ${response.body}',
    );
  }

  Future<PostJson> deletePost({
    required int postId,
    required int userId,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/posts/$postId',
    ).replace(queryParameters: {'userId': userId.toString()});

    final response = await _client.delete(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as PostJson;
    }

    throw Exception(
      'Gönderi silinemedi (${response.statusCode}): ${response.body}',
    );
  }

  void dispose() {
    _client.close();
  }
}
