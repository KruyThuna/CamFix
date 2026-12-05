import 'dart:io';

import 'package:dio/dio.dart';

import '../../../services/api_config.dart';
import '../../../services/token_store.dart';
import '../models/post_model.dart';

class PostService {
  PostService._();
  static final PostService instance = PostService._();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  Future<Map<String, String>> _authHeaders() async {
    final token = await TokenStore.instance.read();
    return {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  String get _baseUrl => ApiConfig.baseUrl;

  /// Creates a new post with multiple image attachments.
  /// Reports upload progress via [onSendProgress].
  Future<PostModel> createPost({
    required String title,
    String? description,
    required List<File> imageFiles,
    ProgressCallback? onSendProgress,
  }) async {
    final headers = await _authHeaders();
    final url = '$_baseUrl/api/posts';

    final formData = FormData();
    formData.fields.add(MapEntry('title', title));
    if (description != null && description.isNotEmpty) {
      formData.fields.add(MapEntry('description', description));
    }

    for (int i = 0; i < imageFiles.length; i++) {
      final file = imageFiles[i];
      final fileName = file.path.split(Platform.pathSeparator).last;
      formData.files.add(
        MapEntry(
          'images',
          await MultipartFile.fromFile(file.path, filename: fileName),
        ),
      );
    }

    final response = await _dio.post(
      url,
      data: formData,
      options: Options(headers: headers),
      onSendProgress: onSendProgress,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PostModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create post: ${response.statusMessage}');
  }

  /// Retrieves all posts feed.
  Future<List<PostModel>> getAllPosts() async {
    final url = '$_baseUrl/api/posts';
    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      final list = response.data as List<dynamic>? ?? [];
      return list
          .map((item) => PostModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to fetch posts: ${response.statusMessage}');
  }

  /// Retrieves single post details by ID.
  Future<PostModel> getPostById(int id) async {
    final url = '$_baseUrl/api/posts/$id';
    final response = await _dio.get(url);

    if (response.statusCode == 200) {
      return PostModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Failed to fetch post details: ${response.statusMessage}');
  }

  /// Deletes a post by ID.
  Future<void> deletePost(int id) async {
    final headers = await _authHeaders();
    final url = '$_baseUrl/api/posts/$id';
    final response = await _dio.delete(url, options: Options(headers: headers));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete post: ${response.statusMessage}');
    }
  }

  /// Deletes a specific image from a post by image ID.
  Future<void> deleteImage(int imageId) async {
    final headers = await _authHeaders();
    final url = '$_baseUrl/api/images/$imageId';
    final response = await _dio.delete(url, options: Options(headers: headers));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete image: ${response.statusMessage}');
    }
  }

  /// Standalone image upload (e.g. for profile photo or chat).
  Future<String> uploadSingleImage(
    File file, {
    String folder = 'posts',
    ProgressCallback? onSendProgress,
  }) async {
    final headers = await _authHeaders();
    final url = '$_baseUrl/api/images/upload';

    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'folder': folder,
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    final response = await _dio.post(
      url,
      data: formData,
      options: Options(headers: headers),
      onSendProgress: onSendProgress,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data as Map<String, dynamic>;
      return (data['imageUrl'] ?? '').toString();
    }
    throw Exception('Failed to upload image: ${response.statusMessage}');
  }
}
