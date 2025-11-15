package itsa;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

import org.junit.jupiter.api.Test;

import itsa.messaging.ClientEventPublisher;
import itsa.messaging.CommunicationEventPublisher;
import itsa.messaging.EmailService;

public class ClientServiceTest {

    @Test
    void addClient_PublishesEventAndSendsEmail() {
        ClientRepository clientRepo = mock(ClientRepository.class);
        AccountRepository accountRepo = mock(AccountRepository.class);
        ClientEventPublisher publisher = mock(ClientEventPublisher.class);
        EmailService email = mock(EmailService.class);
        CommunicationEventPublisher communicationEventPublisher = mock(CommunicationEventPublisher.class);
        
    ClientService svc = new ClientService(clientRepo, accountRepo, publisher, email, communicationEventPublisher);

        Client c = new Client();
        c.setFirstName("Alice");
        c.setLastName("Doe");
        c.setEmail("alice@example.com");

        // call with actor email (service sends notifications to the actor)
        svc.addClient(c, "alice@example.com");

        verify(clientRepo, times(1)).save(any(Client.class));
        verify(publisher, times(1)).publishCreated(any(Client.class));
        // new service also emits a structured CRUD created event
        verify(publisher, times(1)).publishCrudCreated(any(Client.class));
        // Email API changed to sendSimple(actorEmail, subject, body)
        verify(email, times(1)).sendSimple(eq("alice@example.com"), anyString(), anyString());
    }
}
