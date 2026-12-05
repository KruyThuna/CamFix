package com.api.common.config;

import java.io.File;
import java.nio.file.Path;
import java.nio.file.Paths;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class ImageConfig implements WebMvcConfigurer {

    private static final Logger log = LoggerFactory.getLogger(ImageConfig.class);

    @Value("${app.upload.dir:uploads}")
    private String configuredUploadDir;

    public Path getResolvedUploadPath() {
        Path direct = Paths.get(configuredUploadDir).toAbsolutePath().normalize();
        if (direct.toFile().exists()) {
            return direct;
        }
        // If run from Backend/ subfolder during local development
        Path parent = Paths.get("..", configuredUploadDir).toAbsolutePath().normalize();
        if (parent.toFile().exists()) {
            return parent;
        }
        // If not exists yet, create it at the direct path
        File f = direct.toFile();
        if (!f.exists()) {
            f.mkdirs();
        }
        return direct;
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        Path uploadPath = getResolvedUploadPath();
        String uploadUri = uploadPath.toUri().toString();
        if (!uploadUri.endsWith("/")) {
            uploadUri += "/";
        }
        log.info("Serving uploaded images: /uploads/** -> {}", uploadUri);

        registry.addResourceHandler("/uploads/**")
                .addResourceLocations(uploadUri)
                .setCachePeriod(3600);
    }

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/uploads/**")
                .allowedOrigins("*")
                .allowedMethods("GET", "HEAD", "OPTIONS");
    }
}
