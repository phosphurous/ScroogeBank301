package itsa;

import jakarta.annotation.PostConstruct;
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.util.Assert;
import org.springframework.stereotype.Service;

@Service
public class ClientService {
	private static final Map<String, Client> clients = new HashMap<>();

	//@PostConstruct
	public ClientService() {
		Client c1 = new Client(
            "1", "John", "Smith",
            new Date(90, 6, 15),
            "Male", "john.smith@example.com",
            "555-123-4567", "123 Main St", "New York", "NY", "USA", "10001"
        );

        Client c2 = new Client(
            "2", "Emily", "Johnson",
            new Date(85, 2, 20),
            "Female", "emily.johnson@example.com",
            "555-987-6543", "456 Oak Avenue", "Los Angeles", "CA", "USA", "90001"
        );

        Client c3 = new Client(
            "3", "Michael", "Williams",
            new Date(95, 10, 5),
            "Male", "michael.williams@example.com",
            "555-678-9012", "789 Pine Road", "Chicago", "IL", "USA", "60601"
        );

		clients.put(c1.getClientId(), c1);
		clients.put(c2.getClientId(), c2);
		clients.put(c3.getClientId(), c3);

	}
	
	public List<Client> getAllClients() {
		return new ArrayList(clients.values());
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
}

