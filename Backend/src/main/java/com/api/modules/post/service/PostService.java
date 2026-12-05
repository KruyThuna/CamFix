package com.api.modules.post.service;

import java.util.List;

import org.springframework.web.multipart.MultipartFile;

import com.api.modules.post.dto.PostResponse;

public interface PostService {

    PostResponse createPost(String authHeader, String title, String description, List<MultipartFile> files);

    List<PostResponse> getAllPosts();

    PostResponse getPostById(Long id);

    PostResponse updatePost(String authHeader, Long id, String title, String description, List<MultipartFile> newFiles, List<String> keepImageUrls);

    void deletePost(String authHeader, Long id);

    void deleteImage(String authHeader, Long imageId);
}
