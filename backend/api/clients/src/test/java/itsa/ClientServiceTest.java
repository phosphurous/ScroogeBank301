package itsa;

import static org.mockito.Mockito.*;

import org.junit.jupiter.api.Test;

import itsa.messaging.ClientEventPublisher;
import itsa.messaging.EmailService;

public class ClientServiceTest {

    @Test
    void addClient_PublishesEventAndSendsEmail() {
        ClientRepository clientRepo = mock(ClientRepository.class);
        AccountRepository accountRepo = mock(AccountRepository.class);
        ClientEventPublisher publisher = mock(ClientEventPublisher.class);
        EmailService email = mock(EmailService.class);

        ClientService svc = new ClientService(clientRepo, accountRepo, publisher, email);

        Client c = new Client();
        c.setFirstName("Alice");
        c.setLastName("Doe");
        c.setEmail("alice@example.com");

        svc.addClient(c);

        verify(clientRepo, times(1)).save(any(Client.class));
        verify(publisher, times(1)).publishCreated(any(Client.class));
        verify(email, times(1)).sendWelcome(eq("alice@example.com"), eq("Alice"));
    }
}
