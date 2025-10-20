# --- Stage 1: Build the application (using Maven and JDK) ---
# We use a combined Maven and JDK image for efficient building.
# This image contains everything needed to compile and package the application.
FROM maven:3.9.5-eclipse-temurin-17 AS builder

# Set the working directory for the build stage
WORKDIR /app

# Copy the pom.xml first to download dependencies. This leverages Docker caching.
# Assuming the pom.xml is in the same directory as the Dockerfile context.
COPY pom.xml .

# Download dependencies (this is cached unless pom.xml changes)
RUN mvn dependency:go-offline

# Copy the rest of the source code
COPY src ./src

# Build the application. The result will be in target/*.jar.
RUN mvn clean package -DskipTests

# --- Stage 2: Runtime (Use a lightweight JRE image) ---
# Use the JRE image for a smaller runtime footprint (often 1/4 the size of the JDK image).
FROM eclipse-temurin:17-jre-jammy

# Set the working directory for the runtime environment
WORKDIR /app

# Copy the built JAR from the 'builder' stage.
# We explicitly reference the resulting JAR name.
COPY --from=builder /app/target/transaction-0.0.1-SNAPSHOT.jar app.jar

# Expose the application port
EXPOSE 8080

# Run the application. 
# -Djava.security.egd is a standard optimization for Java in Linux containers.
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
