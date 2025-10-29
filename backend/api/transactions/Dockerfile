# Stage 1: Build JAR
# We use a combined Maven and JDK image for efficient building.
FROM maven:3.9.5-eclipse-temurin-17 AS builder
WORKDIR /app
#setting up for java
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
#build jar
RUN mvn clean package -DskipTests

# Stage 2: Create IMG
FROM eclipse-temurin:17-jdk-jammy
#Set WD
WORKDIR /app
# Copy the Maven-built jar into the container
COPY --from=builder /app/target/transaction-0.0.1-SNAPSHOT.jar app.jar
# Expose port
EXPOSE 8080
# Run the application
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]