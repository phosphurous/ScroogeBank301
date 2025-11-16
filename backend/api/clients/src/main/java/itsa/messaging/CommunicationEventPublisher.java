package itsa.messaging;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.ObjectMapper;

import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

@Component
public class CommunicationEventPublisher {

    private static final Logger log = LoggerFactory.getLogger(CommunicationEventPublisher.class);

    private final SqsClient sqs;
    private final ObjectMapper mapper;
    private final String queueUrl;

    public CommunicationEventPublisher(SqsClient sqs,
                                       ObjectMapper mapper,
                                       // Read queue URL from property, or relaxed env name SQS_QUEUE_URL as fallback
                                       @Value("${sqs.queue-url:${sqs.queueUrl:${SQS_QUEUE_URL:}}}") String queueUrl) {
        this.sqs = sqs;
        this.mapper = mapper;
        this.queueUrl = queueUrl;
    }

    public void publish(String eventType,
                        String clientId,
                        String communicationId,
                        String status,
                        Long latencyMs,
                        String correlationId) {
        Map<String, Object> payload = new HashMap<>();
        payload.put("type", eventType); // e.g., communication.sent, communication.failed
        payload.put("source", "clients-service");
        payload.put("ts", Instant.now().toString());
        payload.put("clientId", clientId);
        payload.put("communicationId", communicationId);
        payload.put("status", status);
        if (latencyMs != null) payload.put("latencyMs", latencyMs);
        if (correlationId != null && !correlationId.isBlank()) payload.put("correlationId", correlationId);

        try {
            String body = mapper.writeValueAsString(payload);
            sqs.sendMessage(SendMessageRequest.builder()
                    .queueUrl(queueUrl)
                    .messageBody(body)
                    .build());
            log.info("Published communication event to SQS: {} {}", eventType, communicationId);
        } catch (Exception e) {
            log.error("Failed to publish SQS communication event", e);
        }
    }
}
