package itsa;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

import java.net.InetAddress;
import java.net.UnknownHostException;
import java.util.NoSuchElementException;
import java.util.Optional;

@RestController
public class ClientController {

    private final ClientService clientService;

    public ClientController(ClientService clientService) {
        this.clientService = clientService;
    }

    @GetMapping("/api/client/health")
    public String health() {
        try {
            InetAddress ip = InetAddress.getLocalHost();
            return "Hello, World! From IP: " + ip.getHostAddress();
        } catch (Exception e) {
            return "Hello, World!";
        }
    }

    // sample request GET /api/client/clients?page=0&size=5
    @GetMapping("/api/client/clients")
    public PaginatedResponse<Client> getAllClients(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(name = "q") Optional<String> q) {
        return clientService.getAllClients(page, size, q);
    }

    // sample request GET /api/client/clients/1/accounts?page=0&size=5
    @GetMapping("/api/client/clients/{clientId}/accounts")
    public PaginatedResponse<Account> getClientAccounts(
            @PathVariable String clientId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return clientService.getClientAccounts(clientId, page, size);
    }

    @GetMapping("/api/client/clients/{clientId}")
    public Client getClient(@PathVariable String clientId) {
        return clientService.getClient(clientId);
    }

    @PostMapping("/api/client/clients")
    public ResponseEntity<?> addClient(@Valid @RequestBody Client client,
                                       @org.springframework.web.bind.annotation.RequestHeader(value = "X-User-Email", required = false) String userEmail) {
        try {
            Client saved = clientService.addClient(client);
            return ResponseEntity.status(HttpStatus.CREATED).body(saved);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

    @PostMapping("/api/client/clients/{clientId}/verify")
    public ResponseEntity<String> verifyClient(@PathVariable String clientId) {
        try {
            if (clientService.verifyClient(clientId)) {
                return ResponseEntity.ok("Verification successful");
            } else {
                return ResponseEntity.ok("Verificiation failed");
            }
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

    @PutMapping("/api/client/clients/{clientId}")
    public ResponseEntity<?> updateClient(@Valid @PathVariable String clientId,
                                          @RequestBody Client client,
                                          @org.springframework.web.bind.annotation.RequestHeader(value = "X-User-Email", required = false) String userEmail) {
        try {
            Client updated = clientService.updateClient(clientId, client);
            return ResponseEntity.status(HttpStatus.CREATED).body(updated);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

    @DeleteMapping("/api/client/clients/{clientId}")
    public ResponseEntity<?> deleteClient(@PathVariable String clientId,
                                          @org.springframework.web.bind.annotation.RequestHeader(value = "X-User-Email", required = false) String userEmail) {
        try {
            clientService.deleteClient(clientId);
            return ResponseEntity.ok("Client deleted");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

    @PostMapping("/api/client/clients/{clientId}/accounts")
    public ResponseEntity<?> addAccountToClient(@PathVariable String clientId, @Valid @RequestBody Account account) {
        try {
            Account saved = clientService.addAccountToClient(clientId, account);
            return ResponseEntity.status(HttpStatus.CREATED).body(saved);
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

    @DeleteMapping("/api/client/accounts/{accountId}")
    public ResponseEntity<?> deleteAccountFromClient(@PathVariable String accountId) {
        try {
            clientService.deleteAccountFromClient(accountId);
            return ResponseEntity.ok("Client deleted");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Something went wrong: " + e.getMessage());
        }
    }

}
