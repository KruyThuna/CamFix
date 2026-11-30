package com.api.modules.post.dto;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

import com.api.modules.post.entity.Post;

public class PostResponse {
    private Long postId;
    private Long userId;
    private String authorName;
    private String authorAvatar;
    private String title;
    private String description;
    private List<PostImageResponse> images = new ArrayList<>();
    private List<String> imageUrls = new ArrayList<>();
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public PostResponse() {}

    public static PostResponse from(Post post) {
        if (post == null) return null;
        PostResponse resp = new PostResponse();
        resp.setPostId(post.getPostId());
        if (post.getUser() != null) {
            resp.setUserId(post.getUser().getUserId());
            String name = (post.getUser().getFirstName() != null ? post.getUser().getFirstName() : "")
                    + (post.getUser().getLastName() != null && !"-".equals(post.getUser().getLastName())
                            ? " " + post.getUser().getLastName()
                            : "");
            resp.setAuthorName(name.trim().isEmpty() ? "CamFix User" : name.trim());
            resp.setAuthorAvatar(post.getUser().getProfileImage());
        }
        resp.setTitle(post.getTitle());
        resp.setDescription(post.getDescription());
        if (post.getImages() != null) {
            resp.setImages(post.getImages().stream().map(PostImageResponse::from).collect(Collectors.toList()));
            resp.setImageUrls(post.getImages().stream().map(img -> img.getImageUrl()).collect(Collectors.toList()));
        }
        resp.setCreatedAt(post.getCreatedAt());
        resp.setUpdatedAt(post.getUpdatedAt());
        return resp;
    }

    public Long getPostId() {
        return postId;
    }

    public void setPostId(Long postId) {
        this.postId = postId;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getAuthorName() {
        return authorName;
    }

    public void setAuthorName(String authorName) {
        this.authorName = authorName;
    }

    public String getAuthorAvatar() {
        return authorAvatar;
    }

    public void setAuthorAvatar(String authorAvatar) {
        this.authorAvatar = authorAvatar;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public List<PostImageResponse> getImages() {
        return images;
    }

    public void setImages(List<PostImageResponse> images) {
        this.images = images;
    }

    public List<String> getImageUrls() {
        return imageUrls;
    }

    public void setImageUrls(List<String> imageUrls) {
        this.imageUrls = imageUrls;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}
