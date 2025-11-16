package itsa.messaging;

import java.net.URI;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sesv2.SesV2Client;
import software.amazon.awssdk.services.sesv2.SesV2ClientBuilder;

@Configuration
public class SesConfig {

    // Region can be provided by property aws.region or by env AWS_REGION
    @Value("${aws.region:${AWS_REGION:us-east-1}}")
    private String awsRegion;

    // Optional endpoint override (used for LocalStack/testing). Can be set via property aws.endpoint or env AWS_ENDPOINT
    @Value("${aws.endpoint:${AWS_ENDPOINT:}}")
    private String awsEndpoint;

    @Bean
    public SesV2Client sesV2Client() {
        System.out.println("AWS Endpoint: " + awsEndpoint + ", AWS Region: " + awsRegion);

        SesV2ClientBuilder b = SesV2Client.builder()
                .region(Region.of(awsRegion))
                .credentialsProvider(DefaultCredentialsProvider.create());
        if (awsEndpoint != null && !awsEndpoint.isBlank()) {
            b = b.endpointOverride(URI.create(awsEndpoint));
        }
        return b.build();
    }
}
