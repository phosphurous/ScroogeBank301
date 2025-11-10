package itsa;

import java.util.Map;
import java.util.UUID;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import itsa.messaging.EmailService;
import itsa.messaging.CommunicationEventPublisher;
import itsa.messaging.LoggingStatusClient;

@RestController
@RequestMapping("/communications")
public class CommunicationController {

    private final EmailService emailService;
    private final CommunicationEventPublisher commPublisher;
    private final LoggingStatusClient loggingStatusClient;

    public CommunicationController(EmailService emailService, CommunicationEventPublisher commPublisher, LoggingStatusClient loggingStatusClient) {
        this.emailService = emailService;
        this.commPublisher = commPublisher;
        this.loggingStatusClient = loggingStatusClient;
    }

    @PostMapping
    public ResponseEntity<?> createCommunication(@RequestBody Map<String, Object> body) {
        String to = (String) body.getOrDefault("to", null);
        String subject = (String) body.getOrDefault("subject", "Notification");
        String message = (String) body.getOrDefault("message", "");
        String clientId = (String) body.getOrDefault("clientId", null);
        String correlationId = (String) body.getOrDefault("correlationId", clientId);

        String communicationId = UUID.randomUUID().toString();

        long start = System.nanoTime();
        String status = "SUCCESS";
        try {
            emailService.sendSimple(to, subject, message);
        } catch (Exception e) {
            status = "FAILURE";
        } finally {
            long latencyMs = (System.nanoTime() - start) / 1_000_000L;
            String eventType = status.equals("SUCCESS") ? "communication.sent" : "communication.failed";
            commPublisher.publish(eventType, clientId, communicationId, status, latencyMs, correlationId);
        }

        return ResponseEntity.ok(Map.of(
            "communicationId", communicationId,
            "status", status
        ));
    }

    @GetMapping("/{id}/status")
    public ResponseEntity<?> getStatus(@PathVariable("id") String id) {
        try {
            Map<String, Object> status = loggingStatusClient.getCommunicationStatus(id);
            return ResponseEntity.ok(status);
        } catch (Exception e) {
            return ResponseEntity.status(502).body(Map.of(
                "communicationId", id,
                "error", "Status lookup failed",
                "details", e.getMessage()
            ));
        }
    }
}
