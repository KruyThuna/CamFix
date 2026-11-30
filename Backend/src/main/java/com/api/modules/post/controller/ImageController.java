package com.api.modules.post.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.api.common.security.AuthSupport;
import com.api.modules.post.dto.ImageUploadResponse;
import com.api.modules.post.service.ImageUploadService;
import com.api.modules.post.service.PostService;
import com.api.modules.user.entity.Users;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Image Management", description = "Upload, serve and delete images securely")
@RestController
@RequestMapping("/api/images")
@CrossOrigin(origins = "*")
public class ImageController {

    private static final String AUTH = "Authorization";

    private final ImageUploadService imageUploadService;
    private final PostService postService;
    private final AuthSupport authSupport;

    public ImageController(
            ImageUploadService imageUploadService,
            PostService postService,
            AuthSupport authSupport) {
        this.imageUploadService = imageUploadService;
        this.postService = postService;
        this.authSupport = authSupport;
    }

    @Operation(summary = "Upload image file", description = "Uploads single image file into posts, profiles, technicians, services, or chat folder")
    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ImageUploadResponse> upload(
            @RequestHeader(value = AUTH, required = false) String authHeader,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "folder", defaultValue = "posts") String folder) {
        Users caller = authSupport.currentUser(authHeader);

        String url = imageUploadService.storeImage(file, folder);
        ImageUploadResponse response = new ImageUploadResponse(
                true,
                "Image uploaded successfully",
                url,
                file.getOriginalFilename(),
                file.getSize()
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @Operation(summary = "Delete post image by ID", description = "Deletes an image from a post and removes it from disk")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteImage(
            @RequestHeader(value = AUTH, required = false) String authHeader,
            @PathVariable("id") Long id) {
        postService.deleteImage(authHeader, id);
        return ResponseEntity.noContent().build();
    }
}
