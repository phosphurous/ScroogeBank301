package itsa;

import java.util.HashMap;
import java.util.Map;
import java.util.NoSuchElementException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.stereotype.Service;

@Service
public class ClientService {
    private static final Map<String, Client> clients = new HashMap<>();
    private static final Map<String, Account> accounts = new HashMap<>();

    // @PostConstruct
    public ClientService() {
        Account a1 = new Account("1",
                "Savings", "Active",
                LocalDate.of(2020, 1, 15),
                1000.0, "SGD", "BR001");
        Account a2 = new Account("2",
                "Checking", "Active",
                LocalDate.of(2021, 6, 10),
                500.0, "SGD", "BR002");
        Account a3 = new Account("3",
                "Business", "Pending",
                LocalDate.of(2022, 3, 5),
                2000.0, "SGD", "BR003");

        Client c1 = new Client(
                "1", "John", "Smith",
                new Date(90, 6, 15),
                "Male", "john.smith@example.com",
                "+65", "12345678", "123 Main St", "New York", "NY", "USA", "10001");

        c1.addAccount(a1);
        c1.addAccount(a2);

        Client c2 = new Client(
                "2", "Emily", "Johnson",
                new Date(85, 2, 20),
                "Female", "emily.johnson@example.com",
                "+65", "87654321", "456 Oak Avenue", "Los Angeles", "CA", "USA", "90001");

        c2.addAccount(a3);

        Client c3 = new Client(
                "3", "Michael", "Williams",
                new Date(95, 10, 5),
                "Male", "michael.williams@example.com",
                "+65", "98765432", "789 Pine Road", "Chicago", "IL", "USA", "60601");

        clients.put(c1.getClientId(), c1);
        clients.put(c2.getClientId(), c2);
        clients.put(c3.getClientId(), c3);
        accounts.put(a1.getAccountId(), a1);
        accounts.put(a2.getAccountId(), a2);
        accounts.put(a3.getAccountId(), a3);

    }

    public List<Client> getAllClients(int page, int size) {
        return clients.values().stream()
                .skip((long) page * size)
                .limit(size)
                .toList();
    }

    public Client getClient(String id) {
        return clients.get(id);
    }

    public Client addClient(Client client) {
        clients.put(client.getClientId(), client);
        return client;
    }

    public boolean verifyClient(String clientId) {
        Client client = getClient(clientId);
        // write verfication logic here
        return true;
    }

    public Client updateClient(String clientId, Client client) {
        clients.put(clientId, client);
        return client;
    }

    public void deleteClient(String clientId) {
        clients.remove(clientId);
    }

    public Account addAccountToClient(String clientId, Account account) {
        Client client = clients.get(clientId);
        if (client == null) throw new NoSuchElementException("Client not found: " + clientId);
        client.addAccount(account);
        accounts.put(account.getAccountId(), account); //delete later (simulate db row insertion)
        return account;
    }

    public void deleteAccountFromClient(String accountId) {
        Account account = accounts.get(accountId);
        if (account == null) throw new NoSuchElementException("Account not found: " + accountId);
        Client client = account.getClient();
        client.removeAccount(account);
        accounts.remove(accountId); //delete later (simulate db row deletion)
    }
}
