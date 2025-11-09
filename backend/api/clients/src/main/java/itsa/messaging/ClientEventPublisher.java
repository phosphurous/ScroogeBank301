package itsa.messaging;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.ObjectMapper;

import itsa.Client;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

@Component
public class ClientEventPublisher {

    private static final Logger log = LoggerFactory.getLogger(ClientEventPublisher.class);

    private final SqsClient sqs;
    private final ObjectMapper mapper;
    private final String queueUrl;

    public ClientEventPublisher(SqsClient sqs,
                                ObjectMapper mapper,
                                @Value("${sqs.queue-url:${sqs.queueUrl}}") String queueUrl) {
        this.sqs = sqs;
        this.mapper = mapper;
        this.queueUrl = queueUrl;
    }

    public void publishCreated(Client client) { publish("client.created", client); }
    public void publishUpdated(Client client) { publish("client.updated", client); }
    public void publishDeleted(String clientId) {
        Map<String, Object> payload = base("client.deleted");
        payload.put("clientId", clientId);
        send(payload);
    }

    private void publish(String type, Client c) {
        Map<String, Object> payload = base(type);
        payload.put("clientId", c.getClientId());
        payload.put("firstName", c.getFirstName());
        payload.put("lastName", c.getLastName());
        payload.put("email", c.getEmail());
        payload.put("status", "SUCCESS");
        payload.put("correlationId", c.getClientId());
        send(payload);
    }

    private Map<String, Object> base(String type) {
        Map<String, Object> m = new HashMap<>();
        m.put("type", type);
        m.put("source", "clients-service");
        m.put("ts", Instant.now().toString());
        // latencyMs left null for these synchronous events
        return m;
    }

    private void send(Map<String, Object> payload) {
        try {
            String body = mapper.writeValueAsString(payload);
            sqs.sendMessage(SendMessageRequest.builder()
                    .queueUrl(queueUrl)
                    .messageBody(body)
                    .build());
            log.info("Published client event to SQS: {}", payload.get("type"));
        } catch (Exception e) {
            log.error("Failed to publish SQS message", e);
        }
    }
}
