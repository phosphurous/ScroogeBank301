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
                Account a4 = new Account("4",
                                "Investment", "Active",
                                LocalDate.of(2023, 2, 20),
                                15000.0, "SGD", "BR004");
                Account a5 = new Account("5",
                                "Student", "Active",
                                LocalDate.of(2021, 9, 1),
                                300.0, "SGD", "BR005");
                Account a6 = new Account("6",
                                "Joint", "Inactive",
                                LocalDate.of(2019, 12, 25),
                                5000.0, "SGD", "BR006");

                Client c1 = new Client(
                                "1", "John", "Smith",
                                new Date(90, 6, 15),
                                "Male", "john.smith@example.com",
                                "+65", "12345678", "123 Main St", "New York", "NY", "USA", "10001");

                c1.addAccount(a1);
                c1.addAccount(a2);
                c1.addAccount(a3);
                c1.addAccount(a4);
                c1.addAccount(a5);
                c1.addAccount(a6);

                Client c2 = new Client(
                                "2", "Emily", "Johnson",
                                new Date(85, 2, 20),
                                "Female", "emily.johnson@example.com",
                                "+65", "87654321", "456 Oak Avenue", "Los Angeles", "CA", "USA", "90001");

                Client c3 = new Client(
                                "3", "Michael", "Williams",
                                new Date(95, 10, 5),
                                "Male", "michael.williams@example.com",
                                "+65", "98765432", "789 Pine Road", "Chicago", "IL", "USA", "60601");

                Client c4 = new Client(
                                "4", "Sarah", "Lee",
                                new Date(92, 3, 12),
                                "Female", "sarah.lee@example.com",
                                "+65", "11223344", "321 Maple St", "Houston", "TX", "USA", "77001");

                Client c5 = new Client(
                                "5", "David", "Brown",
                                new Date(88, 7, 25),
                                "Male", "david.brown@example.com",
                                "+65", "22334455", "654 Cedar Ave", "Phoenix", "AZ", "USA", "85001");

                Client c6 = new Client(
                                "6", "Jessica", "Davis",
                                new Date(93, 11, 30),
                                "Female", "jessica.davis@example.com",
                                "+65", "33445566", "987 Spruce Blvd", "Philadelphia", "PA", "USA", "19101");

                Client c7 = new Client(
                                "7", "Daniel", "Martinez",
                                new Date(87, 5, 18),
                                "Male", "daniel.martinez@example.com",
                                "+65", "44556677", "246 Birch Lane", "San Antonio", "TX", "USA", "78201");

                Client c8 = new Client(
                                "8", "Ashley", "Garcia",
                                new Date(91, 8, 9),
                                "Female", "ashley.garcia@example.com",
                                "+65", "55667788", "135 Willow Dr", "San Diego", "CA", "USA", "92101");

                Client c9 = new Client(
                                "9", "Matthew", "Rodriguez",
                                new Date(89, 1, 22),
                                "Male", "matthew.rodriguez@example.com",
                                "+65", "66778899", "753 Aspen Ct", "Dallas", "TX", "USA", "75201");

                Client c10 = new Client(
                                "10", "Olivia", "Hernandez",
                                new Date(94, 4, 17),
                                "Female", "olivia.hernandez@example.com",
                                "+65", "77889900", "369 Poplar St", "San Jose", "CA", "USA", "95101");

                Client c11 = new Client(
                                "11", "James", "Lopez",
                                new Date(86, 9, 3),
                                "Male", "james.lopez@example.com",
                                "+65", "88990011", "852 Chestnut Ave", "Austin", "TX", "USA", "73301");

                clients.put(c1.getClientId(), c1);
                clients.put(c2.getClientId(), c2);
                clients.put(c3.getClientId(), c3);
                clients.put(c4.getClientId(), c4);
                clients.put(c5.getClientId(), c5);
                clients.put(c6.getClientId(), c6);
                clients.put(c7.getClientId(), c7);
                clients.put(c8.getClientId(), c8);
                clients.put(c9.getClientId(), c9);
                clients.put(c10.getClientId(), c10);
                clients.put(c11.getClientId(), c11);

                accounts.put(a1.getAccountId(), a1);
                accounts.put(a2.getAccountId(), a2);
                accounts.put(a3.getAccountId(), a3);
                accounts.put(a4.getAccountId(), a4);
                accounts.put(a5.getAccountId(), a5);
                accounts.put(a6.getAccountId(), a6);
        }

        public PaginatedResponse<Client> getAllClients(int page, int size, Optional<String> q) {
                // Extract query in lowercase, or empty string if not provided
                String query = q.map(String::toLowerCase).orElse("");

                List<Client> filtered = clients.values().stream()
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
                Client client = clients.get(clientId);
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
                if (client == null)
                        throw new NoSuchElementException("Client not found: " + clientId);
                client.addAccount(account);
                accounts.put(account.getAccountId(), account); // delete later (simulate db row insertion)
                return account;
        }

        public void deleteAccountFromClient(String accountId) {
                Account account = accounts.get(accountId);
                if (account == null)
                        throw new NoSuchElementException("Account not found: " + accountId);
                Client client = account.getClient();
                client.removeAccount(account);
                accounts.remove(accountId); // delete later (simulate db row deletion)
        }
}
