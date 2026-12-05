class PostImageModel {
  final int imageId;
  final String imageUrl;
  final String fileName;
  final String? createdAt;

  const PostImageModel({
    required this.imageId,
    required this.imageUrl,
    required this.fileName,
    this.createdAt,
  });

  factory PostImageModel.fromJson(Map<String, dynamic> json) {
    return PostImageModel(
      imageId: (json['imageId'] as num?)?.toInt() ?? 0,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      fileName: (json['fileName'] ?? '').toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageId': imageId,
      'imageUrl': imageUrl,
      'fileName': fileName,
      'createdAt': createdAt,
    };
  }
}
