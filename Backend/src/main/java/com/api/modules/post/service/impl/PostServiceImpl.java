package com.api.modules.post.service.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.api.common.exception.InvalidCredentialsException;
import com.api.common.security.AuthSupport;
import com.api.modules.post.dto.PostResponse;
import com.api.modules.post.entity.Post;
import com.api.modules.post.entity.PostImage;
import com.api.modules.post.repository.PostImageRepository;
import com.api.modules.post.repository.PostRepository;
import com.api.modules.post.service.ImageUploadService;
import com.api.modules.post.service.PostService;
import com.api.modules.user.entity.Users;

@Service
public class PostServiceImpl implements PostService {

    private static final Logger log = LoggerFactory.getLogger(PostServiceImpl.class);

    private final PostRepository postRepository;
    private final PostImageRepository postImageRepository;
    private final ImageUploadService imageUploadService;
    private final AuthSupport authSupport;

    public PostServiceImpl(
            PostRepository postRepository,
            PostImageRepository postImageRepository,
            ImageUploadService imageUploadService,
            AuthSupport authSupport) {
        this.postRepository = postRepository;
        this.postImageRepository = postImageRepository;
        this.imageUploadService = imageUploadService;
        this.authSupport = authSupport;
    }

    @Override
    @Transactional
    public PostResponse createPost(String authHeader, String title, String description, List<MultipartFile> files) {
        Users author = authSupport.currentUser(authHeader);

        if (title == null || title.trim().isEmpty()) {
            throw new IllegalArgumentException("Post title is required");
        }

        Post post = new Post(author, title.trim(), description != null ? description.trim() : "");
        post = postRepository.save(post);

        if (files != null && !files.isEmpty()) {
            for (MultipartFile file : files) {
                if (file != null && !file.isEmpty()) {
                    String imageUrl = imageUploadService.storeImage(file, "posts");
                    String originalName = file.getOriginalFilename() != null ? file.getOriginalFilename() : "image.jpg";
                    PostImage image = new PostImage(post, imageUrl, originalName);
                    post.addImage(image);
                }
            }
            post = postRepository.save(post);
        }

        log.info("Post created: ID={} by User ID={}", post.getPostId(), author.getUserId());
        return PostResponse.from(post);
    }

    @Override
    @Transactional(readOnly = true)
    public List<PostResponse> getAllPosts() {
        return postRepository.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(PostResponse::from)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public PostResponse getPostById(Long id) {
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Post not found with id: " + id));
        return PostResponse.from(post);
    }

    @Override
    @Transactional
    public PostResponse updatePost(String authHeader, Long id, String title, String description,
                                   List<MultipartFile> newFiles, List<String> keepImageUrls) {
        Users caller = authSupport.currentUser(authHeader);
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Post not found with id: " + id));

        assertCanModify(caller, post);

        if (title != null && !title.trim().isEmpty()) {
            post.setTitle(title.trim());
        }
        if (description != null) {
            post.setDescription(description.trim());
        }

        // Remove old images not in keepImageUrls
        if (keepImageUrls != null) {
            List<PostImage> toRemove = new ArrayList<>();
            for (PostImage existingImg : post.getImages()) {
                if (!keepImageUrls.contains(existingImg.getImageUrl())) {
                    toRemove.add(existingImg);
                }
            }
            for (PostImage img : toRemove) {
                post.removeImage(img);
                imageUploadService.deletePhysicalImage(img.getImageUrl());
            }
        }

        // Append new images
        if (newFiles != null && !newFiles.isEmpty()) {
            for (MultipartFile file : newFiles) {
                if (file != null && !file.isEmpty()) {
                    String imageUrl = imageUploadService.storeImage(file, "posts");
                    String originalName = file.getOriginalFilename() != null ? file.getOriginalFilename() : "image.jpg";
                    PostImage image = new PostImage(post, imageUrl, originalName);
                    post.addImage(image);
                }
            }
        }

        post = postRepository.save(post);
        log.info("Post updated: ID={} by User ID={}", post.getPostId(), caller.getUserId());
        return PostResponse.from(post);
    }

    @Override
    @Transactional
    public void deletePost(String authHeader, Long id) {
        Users caller = authSupport.currentUser(authHeader);
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Post not found with id: " + id));

        assertCanModify(caller, post);

        // Delete physical files
        for (PostImage img : post.getImages()) {
            imageUploadService.deletePhysicalImage(img.getImageUrl());
        }

        postRepository.delete(post);
        log.info("Post deleted: ID={} by User ID={}", id, caller.getUserId());
    }

    @Override
    @Transactional
    public void deleteImage(String authHeader, Long imageId) {
        Users caller = authSupport.currentUser(authHeader);
        PostImage image = postImageRepository.findById(imageId)
                .orElseThrow(() -> new IllegalArgumentException("Image not found with id: " + imageId));

        Post post = image.getPost();
        assertCanModify(caller, post);

        post.removeImage(image);
        postImageRepository.delete(image);
        imageUploadService.deletePhysicalImage(image.getImageUrl());

        log.info("Image deleted: ID={} from Post ID={}", imageId, post.getPostId());
    }

    private void assertCanModify(Users caller, Post post) {
        boolean isOwner = caller.getUserId() != null && caller.getUserId().equals(post.getUser().getUserId());
        boolean isAdmin = "MAIN_ADMIN".equalsIgnoreCase(caller.getRole()) || "ADMIN".equalsIgnoreCase(caller.getRole());
        if (!isOwner && !isAdmin) {
            throw new InvalidCredentialsException("You do not have permission to modify this post");
        }
    }
}
