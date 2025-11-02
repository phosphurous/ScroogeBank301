package com.example.transactions.messaging;

import java.net.URI;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.SqsClientBuilder;

@Configuration
public class SqsConfig {

    @Value("${aws.region:us-east-1}")
    private String awsRegion;

    // Optional: LocalStack endpoint like http://localstack:4566
    @Value("${aws.endpoint:}")
    private String awsEndpoint;

    @Bean
    public SqsClient sqsClient() {
        SqsClientBuilder b = SqsClient.builder()
                .region(Region.of(awsRegion))
                .credentialsProvider(DefaultCredentialsProvider.create());

        if (awsEndpoint != null && !awsEndpoint.isBlank()) {
            b = b.endpointOverride(URI.create(awsEndpoint));
        }
        return b.build();
    }
}
