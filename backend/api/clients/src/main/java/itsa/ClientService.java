package itsa;

import java.util.HashMap;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Optional;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.stereotype.Service;
import org.modelmapper.ModelMapper;

@Service
public class ClientService {
        private final ClientRepository clientRepository;
        private final AccountRepository accountRepository;
        private final ModelMapper mapper = new ModelMapper();

        public ClientService(ClientRepository clientRepository, AccountRepository accountRepository) {
                this.clientRepository = clientRepository;
                this.accountRepository = accountRepository;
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
                clientRepository.save(client);
                return client;
        }

        public boolean verifyClient(String clientId) {
                Client client = getClient(clientId);
                // write verfication logic here
                return true;
        }

        public Client updateClient(String clientId, Client updatedClient) {
                Client existing = clientRepository.findById(clientId)
                .orElseThrow(() -> new NoSuchElementException("Client not found: " + clientId));

                mapper.map(updatedClient, existing);
                return clientRepository.save(existing);
        }

        public void deleteClient(String clientId) {
                clientRepository.deleteById(clientId);
        }

        public Account addAccountToClient(String clientId, Account account) {
                Client client = clientRepository.findById(clientId).orElse(null);
                if (client == null)
                        throw new NoSuchElementException("Client not found: " + clientId);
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
