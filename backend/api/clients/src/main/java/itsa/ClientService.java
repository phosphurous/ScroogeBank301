package itsa;

import java.util.NoSuchElementException;
import java.util.Optional;
import java.util.UUID;
import java.util.List;

import org.springframework.stereotype.Service;
import itsa.messaging.ClientEventPublisher;
import itsa.messaging.EmailService;
import itsa.messaging.CommunicationEventPublisher;


@Service
public class ClientService {
        private final ClientRepository clientRepository;
        private final AccountRepository accountRepository;
        private final ClientEventPublisher eventPublisher;
        private final EmailService emailService;
        private final CommunicationEventPublisher commPublisher;

        public ClientService(ClientRepository clientRepository, AccountRepository accountRepository,
                        ClientEventPublisher eventPublisher, EmailService emailService,
                        CommunicationEventPublisher commPublisher) {
                this.clientRepository = clientRepository;
                this.accountRepository = accountRepository;
                this.eventPublisher = eventPublisher;
                this.emailService = emailService;
                this.commPublisher = commPublisher;
        }

        public PaginatedResponse<Client> getAllClients(int page, int size, Optional<String> q) {
                // Extract query in lowercase, or empty string if not provided
                String query = q.map(String::toLowerCase).orElse("");

                List<Client> filtered = clientRepository.findAll().stream()
                                .filter(client -> query.isEmpty()
                                                || client.getFirstName().toLowerCase().contains(query)
                                                || client.getLastName().toLowerCase().contains(query))
                                .toList();

                int total = filtered.size();

                List<Client> paged = filtered.stream()
                                .skip((long) page * size)
                                .limit(size)
                                .toList();

                return new PaginatedResponse<>(paged, total, page, size);
        }

        public PaginatedResponse<Account> getClientAccounts(String clientId, int page, int size) {
                Client client = clientRepository.findById(clientId).orElse(null);
                if (client == null)
                        throw new NoSuchElementException("Client not found: " + clientId);
                List<Account> allAccounts = client.getAccounts();
                int total = allAccounts.size();
                List<Account> paged = allAccounts.stream()
                                .skip((long) page * size)
                                .limit(size)
                                .toList();
                return new PaginatedResponse<>(paged, total, page, size);
        }

        public Client getClient(String id) {
                return clientRepository.findById(id)
                                .orElse(null);
        }

        public Client addClient(Client client) {
                if (client.getClientId() == null || client.getClientId().isEmpty()) {
                        client.setClientId(UUID.randomUUID().toString());
                }
                clientRepository.save(client);

                // Publish event for logging service via SQS
                try {
                        eventPublisher.publishCreated(client);
                } catch (Exception e) {
                        // Don't fail the request due to messaging error; just log to stdout
                        System.err.println("Failed to publish client.created event: " + e.getMessage());
                }

                // Send welcome email via SES
                String commId = UUID.randomUUID().toString();
                long start = System.nanoTime();
                try {
                        emailService.sendWelcome(client.getEmail(), client.getFirstName());
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.sent", client.getClientId(), commId, "SUCCESS", latencyMs, client.getClientId());
                } catch (Exception e) {
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.failed", client.getClientId(), commId, "FAILURE", latencyMs, client.getClientId());
                        System.err.println("Failed to send welcome email: " + e.getMessage());
                }

                return client;
        }

        public boolean verifyClient(String clientId) {
                Client client = getClient(clientId);
                // write verfication logic here
                return true;
        }

        public Client updateClient(String clientId, Client updatedClient) {
                Client existing = clientRepository.findById(clientId).orElseThrow(() -> new NoSuchElementException("Client not found: " + clientId));

                existing.setFirstName(updatedClient.getFirstName());
                existing.setLastName(updatedClient.getLastName());
                existing.setDob(updatedClient.getDob());
                existing.setGender(updatedClient.getGender());
                existing.setEmail(updatedClient.getEmail());
                existing.setPhoneNo(updatedClient.getPhoneNo());
                existing.setCountryCode(updatedClient.getCountryCode());
                existing.setAddress(updatedClient.getAddress());
                existing.setCity(updatedClient.getCity());
                existing.setCountry(updatedClient.getCountry());
                existing.setPostalCode(updatedClient.getPostalCode());

                Client saved = clientRepository.save(existing);
                try {
                        eventPublisher.publishUpdated(saved);
                } catch (Exception e) {
                        System.err.println("Failed to publish client.updated event: " + e.getMessage());
                }
                return saved;
                
        }

        public void deleteClient(String clientId) {
                clientRepository.deleteById(clientId);
                try {
                        eventPublisher.publishDeleted(clientId);
                } catch (Exception e) {
                        System.err.println("Failed to publish client.deleted event: " + e.getMessage());
                }
        }

        public Account addAccountToClient(String clientId, Account account) {
                Client client = clientRepository.findById(clientId).orElse(null);
                if (client == null)
                        throw new NoSuchElementException("Client not found: " + clientId);

                if (account.getAccountId() == null || account.getAccountId().isEmpty()) {
                        account.setAccountId(UUID.randomUUID().toString());
                }
                client.addAccount(account);
                clientRepository.save(client);
                return account;
        }

        public void deleteAccountFromClient(String accountId) {
                Account account = accountRepository.findById(accountId).orElse(null);
                if (account == null)
                        throw new NoSuchElementException("Account not found: " + accountId);
                Client client = account.getClient();
                client.removeAccount(account);
                clientRepository.save(client);
        }
}
