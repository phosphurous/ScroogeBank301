#Lightweight OpenJDK 17 image
FROM eclipse-temurin:17-jdk-jammy

#Set WD
WORKDIR /app

# Copy the Maven-built jar into the container
COPY target/transaction-0.0.1-SNAPSHOT.jar app.jar

# Expose port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java","-jar","app.jar"]