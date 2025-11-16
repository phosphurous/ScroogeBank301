package itsa.messaging;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import software.amazon.awssdk.services.sesv2.SesV2Client;
import software.amazon.awssdk.services.sesv2.model.Body;
import software.amazon.awssdk.services.sesv2.model.Content;
import software.amazon.awssdk.services.sesv2.model.Destination;
import software.amazon.awssdk.services.sesv2.model.EmailContent;
import software.amazon.awssdk.services.sesv2.model.SendEmailRequest;

@Service
public class EmailService {

    private static final Logger log = LoggerFactory.getLogger(EmailService.class);

    private final SesV2Client ses;

    @Value("${ses.sender:${SES_SENDER_EMAIL:}}")
    private String sender;

    @Value("${ses.defaultRecipient:${SES_TO_EMAIL:}}")
    private String defaultRecipient;

    public EmailService(SesV2Client ses) {
        System.out.println("Sender email: " + sender + ", Default recipient email: " + defaultRecipient);
        this.ses = ses;
    }

    public void sendWelcome(String to, String clientName) {
        String subject = "Welcome to Scrooge Bank";
        String text = String.format("Hello %s,\n\nYour client profile has been created successfully.\n\n— Scrooge Bank", clientName == null ? "there" : clientName);
        sendSimple(to, subject, text);
    }

    public void sendSimple(String to, String subject, String text) {
        try {
            String toUse = (to == null || to.isBlank()) ? defaultRecipient : to;
            if (toUse == null || toUse.isBlank()) {
                log.warn("SES recipient not configured; skipping email");
                return;
            }
            if (sender == null || sender.isBlank()) {
                log.warn("SES sender not configured; skipping email");
                return;
            }

            SendEmailRequest req = SendEmailRequest.builder()
                .fromEmailAddress(sender)
                .destination(Destination.builder().toAddresses(toUse).build())
                .content(EmailContent.builder()
                    .simple(software.amazon.awssdk.services.sesv2.model.Message.builder()
                        .subject(Content.builder().data(subject).build())
                        .body(Body.builder().text(Content.builder().data(text).build()).build())
                        .build())
                    .build())
                .build();

            ses.sendEmail(req);
            log.info("Sent SES email to {} with subject '{}'", toUse, subject);
        } catch (Exception e) {
            log.error("Failed to send SES email", e);
        }
    }
}
