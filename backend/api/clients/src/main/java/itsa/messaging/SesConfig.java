package itsa.messaging;

import java.net.URI;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.AwsSessionCredentials;
import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.auth.credentials.AwsCredentialsProvider;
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

    @Value("${aws.access-key-id:${AWS_ACCESS_KEY_ID:}}")
    private String accessKeyId;

    @Value("${aws.secret-access-key:${AWS_SECRET_ACCESS_KEY:}}")
    private String secretAccessKey;

    @Value("${aws.session-token:${AWS_SESSION_TOKEN:}}")
    private String sessionToken;

    @Bean
    public SesV2Client sesV2Client() {
        System.out.println("AWS Endpoint: " + awsEndpoint + ", AWS Region: " + awsRegion);

        SesV2ClientBuilder b = SesV2Client.builder()
                .region(Region.of(awsRegion))
                .credentialsProvider(resolveCredentialsProvider());
        if (awsEndpoint != null && !awsEndpoint.isBlank()) {
            b = b.endpointOverride(URI.create(awsEndpoint));
        }
        return b.build();
    }

    private AwsCredentialsProvider resolveCredentialsProvider() {
        boolean hasAccessKey = accessKeyId != null && !accessKeyId.isBlank();
        boolean hasSecretKey = secretAccessKey != null && !secretAccessKey.isBlank();
        if (hasAccessKey && hasSecretKey) {
            if (sessionToken != null && !sessionToken.isBlank()) {
                return StaticCredentialsProvider.create(AwsSessionCredentials.create(accessKeyId, secretAccessKey, sessionToken));
            }
            return StaticCredentialsProvider.create(AwsBasicCredentials.create(accessKeyId, secretAccessKey));
        }
        return DefaultCredentialsProvider.create();
    }
}
