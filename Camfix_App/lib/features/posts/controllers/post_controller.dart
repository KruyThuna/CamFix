import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../services/current_user.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class PostController extends GetxController {
  static PostController get to => Get.find<PostController>();

  final PostService _service = PostService.instance;
  final ImagePicker _picker = ImagePicker();

  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxList<File> selectedImages = <File>[].obs;

  int get currentUserId => CurrentUser.instance.value?.id ?? 0;

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

  /// Fetches all posts from the server.
  Future<void> fetchPosts() async {
    isLoading.value = true;
    try {
      final list = await _service.getAllPosts();
      posts.assignAll(list);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load posts: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Picks one or more images from device gallery.
  Future<void> pickImagesFromGallery() async {
    try {
      final pickedFiles = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (pickedFiles.isNotEmpty) {
        for (final xFile in pickedFiles) {
          final file = File(xFile.path);
          final sizeInMb = await file.length() / (1024 * 1024);
          if (sizeInMb > 10) {
            Get.snackbar(
              'File Too Large',
              'Image ${xFile.name} exceeds 10MB limit and was skipped.',
              snackPosition: SnackPosition.BOTTOM,
            );
            continue;
          }
          selectedImages.add(file);
        }
      }
    } catch (e) {
      Get.snackbar(
        'Gallery Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Captures a single image from the camera.
  Future<void> pickImageFromCamera() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (picked != null) {
        final file = File(picked.path);
        final sizeInMb = await file.length() / (1024 * 1024);
        if (sizeInMb > 10) {
          Get.snackbar(
            'File Too Large',
            'Captured image exceeds 10MB limit.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        selectedImages.add(file);
      }
    } catch (e) {
      Get.snackbar(
        'Camera Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Removes a selected image by index.
  void removeSelectedImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  /// Clears all picked images.
  void clearSelectedImages() {
    selectedImages.clear();
    uploadProgress.value = 0.0;
  }

  /// Submits post to backend with upload progress indicator.
  Future<bool> createPost(String title, String description) async {
    if (title.trim().isEmpty) {
      Get.snackbar(
        'Validation',
        'Please enter a post title',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isUploading.value = true;
    uploadProgress.value = 0.0;

    try {
      final newPost = await _service.createPost(
        title: title.trim(),
        description: description.trim(),
        imageFiles: selectedImages.toList(),
        onSendProgress: (sent, total) {
          if (total > 0) {
            uploadProgress.value = sent / total;
          }
        },
      );

      posts.insert(0, newPost);
      clearSelectedImages();
      Get.snackbar(
        'Success',
        'Post published successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Upload Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  /// Deletes a post if caller owns it.
  Future<void> deletePost(int postId) async {
    try {
      await _service.deletePost(postId);
      posts.removeWhere((p) => p.postId == postId);
      Get.snackbar(
        'Success',
        'Post deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
