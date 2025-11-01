# ==== 1. Build stage ====
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Copy pom first to leverage Docker layer cache
COPY pom.xml .
RUN mvn -q -e -DskipTests dependency:go-offline

# Now copy source
COPY src ./src

# Package the app
RUN mvn -q -DskipTests package

# ==== 2. Runtime stage ====
FROM eclipse-temurin:17-jre
WORKDIR /app

# Copy the built jar
COPY --from=build /app/target/*.jar app.jar

# Expose Spring Boot default port
EXPOSE 8080

# Make Spring read docker env vars for DB
ENTRYPOINT ["java", "-jar", "app.jar"]
