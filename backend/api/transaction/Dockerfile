# Stage 1: Build JAR
FROM eclipse-temurin:17-jdk-jammy AS builder
WORKDIR /app
#setting up for java
COPY mvnw .
COPY .mvn .mvn
COPY pom.xml .
COPY src ./src
RUN chmod +x mvnw
#build jar
RUN ./mvnw package -DskipTests

# Stage 2: Create IMG
FROM eclipse-temurin:17-jdk-jammy
#Set WD
WORKDIR /app
# Copy the Maven-built jar into the container
COPY --from=builder /app/target/transaction-0.0.1-SNAPSHOT.jar app.jar
# Expose port
EXPOSE 8080
# Run the application
ENTRYPOINT ["java","-jar","app.jar"]