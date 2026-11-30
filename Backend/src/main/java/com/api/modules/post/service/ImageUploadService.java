package com.api.modules.post.service;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.api.common.config.ImageConfig;

@Service
public class ImageUploadService {

    private static final Logger log = LoggerFactory.getLogger(ImageUploadService.class);

    public static final long MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
    private static final Set<String> ALLOWED_FOLDERS = Set.of("posts", "profiles", "technicians", "services", "chat");

    private final ImageConfig imageConfig;

    public ImageUploadService(ImageConfig imageConfig) {
        this.imageConfig = imageConfig;
    }

    /**
     * Validates, saves the image into uploads/{folder}/ with a UUID filename,
     * and returns the relative URL (e.g. "/uploads/posts/abc-123.jpg").
     */
    public String storeImage(MultipartFile file, String subfolder) {
        validateFile(file);

        String targetFolder = normalizeFolder(subfolder);
        String extension = getAndValidateExtension(file);
        validateMagicBytes(file, extension);

        String uniqueFileName = UUID.randomUUID().toString().replace("-", "") + "." + extension;

        Path rootUploadPath = imageConfig.getResolvedUploadPath();
        Path targetDirPath = rootUploadPath.resolve(targetFolder).normalize();

        // Path traversal check
        if (!targetDirPath.startsWith(rootUploadPath)) {
            throw new IllegalArgumentException("Invalid storage destination");
        }

        try {
            if (!Files.exists(targetDirPath)) {
                Files.createDirectories(targetDirPath);
            }
            Path destinationPath = targetDirPath.resolve(uniqueFileName).normalize();
            if (!destinationPath.startsWith(targetDirPath)) {
                throw new IllegalArgumentException("Invalid file destination");
            }

            try (InputStream in = file.getInputStream()) {
                Files.copy(in, destinationPath, StandardCopyOption.REPLACE_EXISTING);
            }

            String relativeUrl = "/uploads/" + targetFolder + "/" + uniqueFileName;
            log.info("Image successfully saved: {} -> {}", file.getOriginalFilename(), destinationPath);
            return relativeUrl;

        } catch (IOException e) {
            log.error("Failed to store image: {}", e.getMessage(), e);
            throw new RuntimeException("Could not store image: " + e.getMessage());
        }
    }

    /**
     * Deletes physical file on disk from relative URL (e.g. "/uploads/posts/xxx.jpg").
     */
    public boolean deletePhysicalImage(String relativeUrl) {
        if (relativeUrl == null || !relativeUrl.startsWith("/uploads/")) {
            return false;
        }
        try {
            String pathPart = relativeUrl.substring("/uploads/".length());
            Path rootUploadPath = imageConfig.getResolvedUploadPath();
            Path filePath = rootUploadPath.resolve(pathPart).normalize();

            // Guard against directory traversal
            if (!filePath.startsWith(rootUploadPath)) {
                log.warn("Path traversal attempt in image delete: {}", relativeUrl);
                return false;
            }

            File file = filePath.toFile();
            if (file.exists() && file.isFile()) {
                boolean deleted = file.delete();
                log.info("Deleted physical image: {} (success: {})", filePath, deleted);
                return deleted;
            }
        } catch (Exception e) {
            log.error("Failed to delete physical image {}: {}", relativeUrl, e.getMessage());
        }
        return false;
    }

    private void validateFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Image file cannot be empty");
        }
        if (file.getSize() > MAX_FILE_SIZE) {
            throw new IllegalArgumentException("Image size exceeds maximum limit of 10MB");
        }
    }

    private String normalizeFolder(String folder) {
        if (folder == null || folder.isBlank()) {
            return "posts";
        }
        String clean = folder.trim().toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9_-]", "");
        if (!ALLOWED_FOLDERS.contains(clean)) {
            return "posts";
        }
        return clean;
    }

    private String getAndValidateExtension(MultipartFile file) {
        String originalName = file.getOriginalFilename();
        if (originalName == null || !originalName.contains(".")) {
            throw new IllegalArgumentException("Image must have a valid extension (.jpg, .jpeg, .png, .webp)");
        }
        String ext = originalName.substring(originalName.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Unsupported image format. Allowed formats: JPG, JPEG, PNG, WEBP");
        }
        return ext;
    }

    /**
     * Validates magic bytes to ensure file content is genuinely an image,
     * not a renamed script or malicious file.
     */
    private void validateMagicBytes(MultipartFile file, String extension) {
        try (InputStream in = file.getInputStream()) {
            byte[] header = new byte[12];
            int read = in.read(header);
            if (read < 4) {
                throw new IllegalArgumentException("Corrupted or incomplete image file");
            }

            // JPEG: FF D8 FF
            boolean isJpeg = (header[0] & 0xFF) == 0xFF && (header[1] & 0xFF) == 0xD8 && (header[2] & 0xFF) == 0xFF;

            // PNG: 89 50 4E 47 (0x89 'P' 'N' 'G')
            boolean isPng = (header[0] & 0xFF) == 0x89 && header[1] == 0x50 && header[2] == 0x4E && header[3] == 0x47;

            // WEBP: RIFF .... WEBP
            boolean isWebp = header.length >= 12
                    && header[0] == 'R' && header[1] == 'I' && header[2] == 'F' && header[3] == 'F'
                    && header[8] == 'W' && header[9] == 'E' && header[10] == 'B' && header[11] == 'P';

            if ("jpg".equals(extension) || "jpeg".equals(extension)) {
                if (!isJpeg) throw new IllegalArgumentException("File content does not match JPEG format");
            } else if ("png".equals(extension)) {
                if (!isPng) throw new IllegalArgumentException("File content does not match PNG format");
            } else if ("webp".equals(extension)) {
                if (!isWebp && !isPng && !isJpeg) {
                    throw new IllegalArgumentException("File content does not match WEBP format");
                }
            }
        } catch (IOException e) {
            throw new IllegalArgumentException("Failed to read image content for validation: " + e.getMessage());
        }
    }
}
