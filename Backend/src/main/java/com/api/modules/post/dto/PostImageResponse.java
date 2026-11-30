package com.api.modules.post.dto;

import java.time.LocalDateTime;

import com.api.modules.post.entity.PostImage;

public class PostImageResponse {
    private Long imageId;
    private String imageUrl;
    private String fileName;
    private LocalDateTime createdAt;

    public PostImageResponse() {}

    public PostImageResponse(Long imageId, String imageUrl, String fileName, LocalDateTime createdAt) {
        this.imageId = imageId;
        this.imageUrl = imageUrl;
        this.fileName = fileName;
        this.createdAt = createdAt;
    }

    public static PostImageResponse from(PostImage entity) {
        if (entity == null) return null;
        return new PostImageResponse(
            entity.getImageId(),
            entity.getImageUrl(),
            entity.getFileName(),
            entity.getCreatedAt()
        );
    }

    public Long getImageId() {
        return imageId;
    }

    public void setImageId(Long imageId) {
        this.imageId = imageId;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getFileName() {
        return fileName;
    }

    public void setFileName(String fileName) {
        this.fileName = fileName;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
