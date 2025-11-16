package itsa;

import java.util.NoSuchElementException;
import java.util.Optional;
import java.util.UUID;
import java.util.List;

import org.springframework.security.core.context.SecurityContextHolder;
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
                // filter clients by the agent (requester) user Id
                String agentId = (String) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
                // Extract query in lowercase, or empty string if not provided
                String query = q.map(String::toLowerCase).orElse("");

                List<Client> filtered = clientRepository.findAll().stream()
                                .filter(client -> client.getCreatedByUserId().equals(agentId))  // only return the agent's own clients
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
                // filter clients by the agent (requester) user Id
                String agentId = (String) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
                Client client = clientRepository.findById(clientId).orElse(null);
                if (client == null)
                        throw new NoSuchElementException("Client not found: " + clientId);
                if (!client.getCreatedByUserId().equals(agentId)) {
                        throw new SecurityException("Cannot access accounts for this client: " + clientId);
                }
                List<Account> allAccounts = client.getAccounts();
                int total = allAccounts.size();
                List<Account> paged = allAccounts.stream()
                                .skip((long) page * size)
                                .limit(size)
                                .toList();
                return new PaginatedResponse<>(paged, total, page, size);
        }

        public Client getClient(String id) {
                String agentId = (String) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
                Client client = clientRepository.findById(id).orElse(null);
                if (client == null) {
                        return null;
                }
                if (!client.getCreatedByUserId().equals(agentId)) {
                        throw new SecurityException("Cannot access accounts for this client: " + id);
                }
                return client;
        }

        public Client addClient(Client client) {
                // attach the authenticated user id to the client
                String userId = (String) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
                client.setCreatedByUserId(userId);

                if (client.getClientId() == null || client.getClientId().isEmpty()) {
                        client.setClientId(UUID.randomUUID().toString());
                }
                clientRepository.save(client);

                // Publish event for logging service via SQS
                try {
                        // publish both the existing lightweight event and a structured CRUD log
                        eventPublisher.publishCreated(client);
                        eventPublisher.publishCrudCreated(client);
                } catch (Exception e) {
                        // Don't fail the request due to messaging error; just log to stdout
                        System.err.println("Failed to publish client.created event: " + e.getMessage());
                }

                // Send welcome email to the client and publish logging event
                String commId = UUID.randomUUID().toString();
                long start = System.nanoTime();
                try {
                        // Use sendSimple to allow custom subject/body for actor notifications
                        String subject = "Client " + client.getClientId() + " was created";
                        String body = String.format(
                                        "Client %s was created in the Scrooge Bank CRM system.\n\nName: %s %s\nEmail: %s",
                                        client.getClientId(), client.getFirstName(), client.getLastName(),
                                        client.getEmail());
                        emailService.sendSimple(client.getEmail(), subject, body);
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.sent", client.getClientId(), commId, "SUCCESS", latencyMs,
                                        client.getClientId());
                } catch (Exception e) {
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.failed", client.getClientId(), commId, "FAILURE",
                                        latencyMs, client.getClientId());
                        System.err.println("Failed to send welcome email to actor: " + e.getMessage());
                }

                return client;
        }

        public boolean verifyClient(String clientId) {
                getClient(clientId);
                // write verification logic here
                return true;
        }

        public Client updateClient(String clientId, Client updatedClient) {
                Client existing = clientRepository.findById(clientId)
                                .orElseThrow(() -> new NoSuchElementException("Client not found: " + clientId));

                // keep a shallow copy of previous values so we can emit attribute-level changes
                Client before = new Client();
                before.setClientId(existing.getClientId());
                before.setFirstName(existing.getFirstName());
                before.setLastName(existing.getLastName());
                before.setDob(existing.getDob());
                before.setGender(existing.getGender());
                before.setEmail(existing.getEmail());
                before.setPhoneNo(existing.getPhoneNo());
                before.setCountryCode(existing.getCountryCode());
                before.setAddress(existing.getAddress());
                before.setCity(existing.getCity());
                before.setCountry(existing.getCountry());
                before.setPostalCode(existing.getPostalCode());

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
                        // keep the previous lightweight event for backwards compatibility
                        eventPublisher.publishUpdated(saved);
                        // and emit attribute-level structured logs
                        eventPublisher.publishCrudUpdated(before, saved);
                } catch (Exception e) {
                        System.err.println("Failed to publish client.updated event: " + e.getMessage());
                }
                // Send notification email about the update and publish communication event
                String commId = UUID.randomUUID().toString();
                long start = System.nanoTime();
                try {
                        // Build a simple message listing changed fields
                        StringBuilder body = new StringBuilder();
                        body.append("Client ");
                        body.append(saved.getClientId());
                        body.append(" profile has been updated. The following attributes may have changed:\n\n");
                        if (before.getFirstName() != null && !before.getFirstName().equals(saved.getFirstName()))
                                body.append("- firstName\n");
                        if (before.getLastName() != null && !before.getLastName().equals(saved.getLastName()))
                                body.append("- lastName\n");
                        if (before.getDob() != null && !before.getDob().equals(saved.getDob()))
                                body.append("- dob\n");
                        if (before.getGender() != null && !before.getGender().equals(saved.getGender()))
                                body.append("- gender\n");
                        if (before.getEmail() != null && !before.getEmail().equals(saved.getEmail()))
                                body.append("- email\n");
                        if (before.getPhoneNo() != null && !before.getPhoneNo().equals(saved.getPhoneNo()))
                                body.append("- phoneNo\n");
                        if (before.getAddress() != null && !before.getAddress().equals(saved.getAddress()))
                                body.append("- address\n");
                        if (before.getCity() != null && !before.getCity().equals(saved.getCity()))
                                body.append("- city\n");
                        if (before.getCountry() != null && !before.getCountry().equals(saved.getCountry()))
                                body.append("- country\n");
                        if (before.getPostalCode() != null && !before.getPostalCode().equals(saved.getPostalCode()))
                                body.append("- postalCode\n");
                        body.append("\nIf you did not request this change, please contact support.");

                        // Send notification to the client
                        emailService.sendSimple(saved.getEmail(),
                                        "Client " + saved.getClientId()
                                                        + " profile was updated in the Scrooge Bank CRM system",
                                        body.toString());
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.sent", saved.getClientId(), commId, "SUCCESS", latencyMs,
                                        saved.getClientId());
                } catch (Exception e) {
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.failed", saved.getClientId(), commId, "FAILURE", latencyMs,
                                        saved.getClientId());
                        System.err.println("Failed to send update notification email: " + e.getMessage());
                }
                return saved;

        }

        public void deleteClient(String clientId) {
                // fetch the client state before deleting so we can log the deletion
                Client beforeDel = clientRepository.findById(clientId).orElse(null);
                clientRepository.deleteById(clientId);
                try {
                        eventPublisher.publishDeleted(clientId);
                        if (beforeDel != null) {
                                eventPublisher.publishCrud("DELETE", "ALL", beforeDel.getClientId(), "", clientId,
                                                clientId, java.time.Instant.now().toString());
                        } else {
                                // No prior client snapshot available; emit a DELETE structured log with empty
                                // before/after
                                eventPublisher.publishCrud("DELETE", "ALL", "", "", clientId, clientId,
                                                java.time.Instant.now().toString());
                        }
                } catch (Exception e) {
                        System.err.println("Failed to publish client.deleted event: " + e.getMessage());
                }

                // Send deletion notification to the client and publish communication event
                String commId = UUID.randomUUID().toString();
                long start = System.nanoTime();
                try {
                        String body = String.format(
                                        "You deleted client %s (id=%s). If this was unexpected, contact support.",
                                        beforeDel != null ? beforeDel.getClientId() : clientId,
                                        beforeDel != null ? beforeDel.getClientId() : clientId);
                        emailService.sendSimple(beforeDel.getEmail(),
                                        "Client " + (beforeDel != null ? beforeDel.getClientId() : clientId)
                                                        + " profile was deleted",
                                        body);
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.sent", clientId, commId, "SUCCESS", latencyMs, clientId);
                } catch (Exception e) {
                        long latencyMs = (System.nanoTime() - start) / 1_000_000L;
                        commPublisher.publish("communication.failed", clientId, commId, "FAILURE", latencyMs, clientId);
                        System.err.println("Failed to send deletion notification to actor: " + e.getMessage());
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
