import 'post_image_model.dart';

class PostModel {
  final int postId;
  final int userId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String description;
  final List<PostImageModel> images;
  final List<String> imageUrls;
  final String? createdAt;
  final String? updatedAt;

  const PostModel({
    required this.postId,
    required this.userId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.description,
    this.images = const [],
    this.imageUrls = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    var rawImages = json['images'] as List<dynamic>? ?? [];
    List<PostImageModel> parsedImages = rawImages
        .map((item) => PostImageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    var rawUrls = json['imageUrls'] as List<dynamic>? ?? [];
    List<String> parsedUrls = rawUrls.map((u) => u.toString()).toList();

    return PostModel(
      postId: (json['postId'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      authorName: (json['authorName'] ?? 'CamFix User').toString(),
      authorAvatar: json['authorAvatar']?.toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      images: parsedImages,
      imageUrls: parsedUrls.isNotEmpty
          ? parsedUrls
          : parsedImages.map((img) => img.imageUrl).toList(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'userId': userId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'title': title,
      'description': description,
      'images': images.map((i) => i.toJson()).toList(),
      'imageUrls': imageUrls,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
