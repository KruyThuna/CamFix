# Stage 1: Build application JAR with Gradle
FROM eclipse-temurin:21-jdk AS builder
WORKDIR /workspace

# Copy gradle wrapper & build configuration
COPY gradlew ./
COPY gradle gradle
COPY build.gradle.kts settings.gradle.kts ./
COPY src src

# Ensure correct line endings and executable permissions on Linux
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew

# Build executable Spring Boot JAR (skipping tests for packaging)
RUN ./gradlew bootJar -x test --no-daemon

# Stage 2: Minimal runtime image
FROM eclipse-temurin:21-jre
WORKDIR /app

RUN useradd --system --create-home --shell /usr/sbin/nologin camfix
COPY --from=builder /workspace/build/libs/api.jar app.jar

RUN mkdir -p /app/uploads && chown -R camfix:camfix /app
USER camfix

EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.jar"]
