package com.api.modules.post.dto;

public class ImageUploadResponse {
    private boolean success;
    private String message;
    private String imageUrl;
    private String fileName;
    private long size;

    public ImageUploadResponse() {}

    public ImageUploadResponse(boolean success, String message, String imageUrl, String fileName, long size) {
        this.success = success;
        this.message = message;
        this.imageUrl = imageUrl;
        this.fileName = fileName;
        this.size = size;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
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

    public long getSize() {
        return size;
    }

    public void setSize(long size) {
        this.size = size;
    }
}
