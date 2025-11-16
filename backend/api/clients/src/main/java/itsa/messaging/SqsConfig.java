package itsa.messaging;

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

    // Region can be provided by property aws.region or by env AWS_REGION
    @Value("${aws.region:${AWS_REGION:us-east-1}}")
    private String awsRegion;

    // Optional LocalStack endpoint, e.g. http://localstack:4566
    // Can be set via property aws.endpoint or env AWS_ENDPOINT
    @Value("${aws.endpoint:${AWS_ENDPOINT:}}")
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
