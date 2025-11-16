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
                                // Read queue URL from property, or relaxed env name SQS_QUEUE_URL as fallback
                                @Value("${sqs.queue-url:${sqs.queueUrl:${SQS_QUEUE_URL:}}}") String queueUrl) {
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

    // New: publish structured CRUD log entries that match the logging schema
    public void publishCrud(String crudOperation, String attributeName, String beforeValue, String afterValue, String agentId, String clientId, String datetime) {
    try {
        Map<String, Object> payload = new HashMap<>();
        payload.put("crud_operation", crudOperation);
        payload.put("attribute_name", attributeName);
        payload.put("before_value", beforeValue == null ? "" : beforeValue);
        payload.put("after_value", afterValue == null ? "" : afterValue);
        payload.put("agent_id", agentId == null ? "" : agentId);
        payload.put("client_id", clientId == null ? "" : clientId);
        payload.put("datetime", datetime == null ? Instant.now().toString() : datetime);

        String body = mapper.writeValueAsString(payload);
        sqs.sendMessage(SendMessageRequest.builder()
            .queueUrl(queueUrl)
            .messageBody(body)
            .build());
        log.info("Published logging payload to SQS: {} {}", crudOperation, attributeName);
        } catch (Exception e) {
            log.error("Failed to publish structured logging message", e);
        }
    }

    public void publishCrudCreated(Client client) {
        try {
            String datetime = Instant.now().toString();
            // For creation send one record listing primary attributes as after_value JSON
            String after = mapper.writeValueAsString(client);
            publishCrud("CREATE", "ALL", "", after, client.getClientId(), client.getClientId(), datetime);
        } catch (Exception e) {
            log.error("Failed to publish created log", e);
        }
    }

    public void publishCrudUpdated(Client before, Client after) {
        String datetime = Instant.now().toString();
        String agent = after != null ? after.getClientId() : "";
        if (before == null || after == null) return;
        // Compare a set of tracked attributes and emit per-attribute logs when changed
        compareAndPublish("firstName", before.getFirstName(), after.getFirstName(), agent, after.getClientId(), datetime);
        compareAndPublish("lastName", before.getLastName(), after.getLastName(), agent, after.getClientId(), datetime);
        compareAndPublish("email", before.getEmail(), after.getEmail(), agent, after.getClientId(), datetime);
        compareAndPublish("address", before.getAddress(), after.getAddress(), agent, after.getClientId(), datetime);
        compareAndPublish("city", before.getCity(), after.getCity(), agent, after.getClientId(), datetime);
        compareAndPublish("country", before.getCountry(), after.getCountry(), agent, after.getClientId(), datetime);
        compareAndPublish("postalCode", before.getPostalCode(), after.getPostalCode(), agent, after.getClientId(), datetime);
        compareAndPublish("phoneNo", before.getPhoneNo(), after.getPhoneNo(), agent, after.getClientId(), datetime);
        compareAndPublish("dob", before.getDob(), after.getDob(), agent, after.getClientId(), datetime);
        compareAndPublish("gender", before.getGender(), after.getGender(), agent, after.getClientId(), datetime);
        compareAndPublish("countryCode", before.getCountryCode(), after.getCountryCode(), agent, after.getClientId(), datetime);
    }

    private void compareAndPublish(String attr, Object beforeVal, Object afterVal, String agent, String clientId, String datetime) {
        String b = beforeVal == null ? "" : beforeVal.toString();
        String a = afterVal == null ? "" : afterVal.toString();
        if (!b.equals(a)) {
            publishCrud("UPDATE", attr, b, a, agent, clientId, datetime);
        }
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
