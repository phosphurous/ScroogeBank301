package com.example.transactions.messaging;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import com.example.transactions.model.Transaction;
import com.fasterxml.jackson.databind.ObjectMapper;

import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

@Component
public class TransactionEventPublisher {

    private static final Logger log = LoggerFactory.getLogger(TransactionEventPublisher.class);

    private final SqsClient sqs;
    private final ObjectMapper mapper;
    private final String queueUrl;

    public TransactionEventPublisher(SqsClient sqs,
                                     ObjectMapper mapper,
                                     @Value("${sqs.queue-url:${sqs.queueUrl}}") String queueUrl) {
        this.sqs = sqs;
        this.mapper = mapper;
        this.queueUrl = queueUrl;
    }

    public void publishCreated(Transaction tx) { publish("transaction.created", tx); }
    public void publishUpdated(Transaction tx) { publish("transaction.updated", tx); }
    public void publishDeleted(UUID id) {
        Map<String, Object> payload = base("transaction.deleted");
        payload.put("id", id);
        send(payload);
    }

    private void publish(String type, Transaction tx) {
        Map<String, Object> payload = base(type);
        payload.put("id", tx.getId());
        payload.put("clientId", tx.getClientId());
        payload.put("transaction", tx.getTransaction());
        payload.put("amount", tx.getAmount());
        payload.put("date", tx.getDate());
        payload.put("status", tx.getStatus());
        payload.put("accountId", tx.getAccountId());
        send(payload);
    }

    private Map<String, Object> base(String type) {
        Map<String, Object> m = new HashMap<>();
        m.put("type", type);
        m.put("source", "transactions-service");
        m.put("ts", Instant.now().toString());
        return m;
    }

    private void send(Map<String, Object> payload) {
        try {
            String body = mapper.writeValueAsString(payload);
            sqs.sendMessage(SendMessageRequest.builder()
                    .queueUrl(queueUrl)
                    .messageBody(body)
                    .build());
            log.info("Published event to SQS: {}", payload.get("type"));
        } catch (Exception e) {
            log.error("Failed to publish SQS message", e);
        }
    }
}
