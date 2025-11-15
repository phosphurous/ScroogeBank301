package itsa;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import itsa.security.TestSecurityConfig;
import org.springframework.context.annotation.Import;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDate;
import java.util.*;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ClientController.class)
@AutoConfigureMockMvc(addFilters = false) 
@Import(TestSecurityConfig.class)
class ClientControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockitoBean
    private ClientService clientService;

    private Client testClient;
    private Account testAccount;

    @BeforeEach
    void setUp() {
        testClient = new Client();
        testClient.setClientId("C001");
        testClient.setFirstName("John");
        testClient.setLastName("Doe");
        testClient.setDob(new Date(946684800000L)); // 2000-01-01
        testClient.setGender("Male");  // male
        testClient.setEmail("john.doe@example.com");
        testClient.setCountryCode("+65");
        testClient.setPhoneNo("12345678");
        testClient.setAddress("123 Main Street");
        testClient.setCity("Singapore");
        testClient.setState("Singapore");
        testClient.setCountry("Singapore");
        testClient.setPostalCode("123456");

        testAccount = new Account();
        testAccount.setAccountType("Savings");
        testAccount.setAccountStatus("Active");
        testAccount.setOpeningDate(LocalDate.of(2024, 1, 1));
        testAccount.setInitialDeposit(1000.0);
        testAccount.setCurrency("SGD");
        testAccount.setBranchId("B001");
    }

    @Test
    void getHello_shouldReturnHelloWorld() throws Exception {
        mockMvc.perform(get("/api/client/health"))
                .andExpect(status().isOk())
                .andExpect(content().string("Hello, World!"));
    }

    @Test
    void getAllClients_withDefaultPagination_shouldReturnClients() throws Exception {
        List<Client> clients = Collections.singletonList(testClient);
        PaginatedResponse<Client> response = new PaginatedResponse<>(clients, 1, 0, 10);

        when(clientService.getAllClients(eq(0), eq(10), any())).thenReturn(response);

        mockMvc.perform(get("/api/client/clients"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].clientId").value("C001"))
                .andExpect(jsonPath("$.items[0].firstName").value("John"))
                .andExpect(jsonPath("$.page").value(0))
                .andExpect(jsonPath("$.size").value(10));

        verify(clientService).getAllClients(eq(0), eq(10), any());
    }

    @Test
    void getAllClients_withCustomPagination_shouldReturnClients() throws Exception {
        List<Client> clients = Collections.singletonList(testClient);
        PaginatedResponse<Client> response = new PaginatedResponse<>(clients, 10, 1, 5);

        when(clientService.getAllClients(eq(1), eq(5), any())).thenReturn(response);

        mockMvc.perform(get("/api/client/clients")
                        .param("page", "1")
                        .param("size", "5"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.page").value(1))
                .andExpect(jsonPath("$.size").value(5));

        verify(clientService).getAllClients(eq(1), eq(5), any());
    }

    @Test
    void getAllClients_withSearchQuery_shouldReturnFilteredClients() throws Exception {
        List<Client> clients = Collections.singletonList(testClient);
        PaginatedResponse<Client> response = new PaginatedResponse<>(clients, 1, 0, 10);

        when(clientService.getAllClients(eq(0), eq(10), eq(Optional.of("John")))).thenReturn(response);

        mockMvc.perform(get("/api/client/clients")
                        .param("q", "John"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].firstName").value("John"));

        verify(clientService).getAllClients(eq(0), eq(10), eq(Optional.of("John")));
    }

    @Test
    void getClientAccounts_shouldReturnAccountsForClient() throws Exception {
        List<Account> accounts = Collections.singletonList(testAccount);
        PaginatedResponse<Account> response = new PaginatedResponse<>(accounts, 1, 0, 10);

        when(clientService.getClientAccounts(eq("C001"), eq(0), eq(10))).thenReturn(response);

        mockMvc.perform(get("/api/client/clients/C001/accounts"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].accountType").value("Savings"))
                .andExpect(jsonPath("$.items[0].accountStatus").value("Active"));

        verify(clientService).getClientAccounts(eq("C001"), eq(0), eq(10));
    }

    @Test
    void getClientAccounts_withCustomPagination_shouldReturnAccounts() throws Exception {
        List<Account> accounts = Collections.singletonList(testAccount);
        PaginatedResponse<Account> response = new PaginatedResponse<>(accounts, 100, 2, 20);

        when(clientService.getClientAccounts(eq("C001"), eq(2), eq(20))).thenReturn(response);

        mockMvc.perform(get("/api/client/clients/C001/accounts")
                        .param("page", "2")
                        .param("size", "20"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.page").value(2))
                .andExpect(jsonPath("$.size").value(20));

        verify(clientService).getClientAccounts(eq("C001"), eq(2), eq(20));
    }

    @Test
    void getClient_shouldReturnClient() throws Exception {
        when(clientService.getClient("C001")).thenReturn(testClient);

        mockMvc.perform(get("/api/client/clients/C001"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.clientId").value("C001"))
                .andExpect(jsonPath("$.firstName").value("John"))
                .andExpect(jsonPath("$.lastName").value("Doe"))
                .andExpect(jsonPath("$.email").value("john.doe@example.com"));

        verify(clientService).getClient("C001");
    }

    @Test
    void addClient_withValidClient_shouldReturnCreatedStatus() throws Exception {
        when(clientService.addClient(any(Client.class), anyString())).thenReturn(testClient);

        mockMvc.perform(post("/api/client/clients")
                        .header("X-User-Email", "tester@example.com")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testClient)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.clientId").value("C001"))
                .andExpect(jsonPath("$.firstName").value("John"));

        verify(clientService).addClient(any(Client.class), anyString());
    }

    @Test
    void addClient_withException_shouldReturnInternalServerError() throws Exception {
        when(clientService.addClient(any(Client.class), anyString()))
                .thenThrow(new RuntimeException("Database error"));

        mockMvc.perform(post("/api/client/clients")
                        .header("X-User-Email", "tester@example.com")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testClient)))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).addClient(any(Client.class), anyString());
    }

    @Test
    void verifyClient_withSuccessfulVerification_shouldReturnOk() throws Exception {
        when(clientService.verifyClient("C001")).thenReturn(true);

        mockMvc.perform(post("/api/client/clients/C001/verify"))
                .andExpect(status().isOk())
                .andExpect(content().string("Verification successful"));

        verify(clientService).verifyClient("C001");
    }

    @Test
    void verifyClient_withFailedVerification_shouldReturnOkWithFailureMessage() throws Exception {
        when(clientService.verifyClient("C001")).thenReturn(false);

        mockMvc.perform(post("/api/client/clients/C001/verify"))
                .andExpect(status().isOk())
                .andExpect(content().string("Verificiation failed"));

        verify(clientService).verifyClient("C001");
    }

    @Test
    void verifyClient_withException_shouldReturnInternalServerError() throws Exception {
        when(clientService.verifyClient("C001"))
                .thenThrow(new RuntimeException("Verification service error"));

        mockMvc.perform(post("/api/client/clients/C001/verify"))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).verifyClient("C001");
    }

    @Test
    void updateClient_withValidClient_shouldReturnCreatedStatus() throws Exception {
        testClient.setFirstName("Jane");
        when(clientService.updateClient(eq("C001"), any(Client.class), anyString())).thenReturn(testClient);

        mockMvc.perform(put("/api/client/clients/C001")
                        .header("X-User-Email", "tester@example.com")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testClient)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.clientId").value("C001"))
                .andExpect(jsonPath("$.firstName").value("Jane"));

        verify(clientService).updateClient(eq("C001"), any(Client.class), anyString());
    }

    @Test
    void updateClient_withException_shouldReturnInternalServerError() throws Exception {
        when(clientService.updateClient(eq("C001"), any(Client.class), anyString()))
                .thenThrow(new RuntimeException("Update failed"));

        mockMvc.perform(put("/api/client/clients/C001")
                        .header("X-User-Email", "tester@example.com")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testClient)))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).updateClient(eq("C001"), any(Client.class), anyString());
    }

    @Test
    void deleteClient_shouldReturnOk() throws Exception {
        doNothing().when(clientService).deleteClient(eq("C001"), anyString());

        mockMvc.perform(delete("/api/client/clients/C001")
                        .header("X-User-Email", "tester@example.com"))
                .andExpect(status().isOk())
                .andExpect(content().string("Client deleted"));

        verify(clientService).deleteClient(eq("C001"), anyString());
    }

    @Test
    void deleteClient_withException_shouldReturnInternalServerError() throws Exception {
        doThrow(new RuntimeException("Delete failed"))
                .when(clientService).deleteClient(eq("C001"), anyString());

        mockMvc.perform(delete("/api/client/clients/C001")
                        .header("X-User-Email", "tester@example.com"))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).deleteClient(eq("C001"), anyString());
    }

    @Test
    void addAccountToClient_withValidAccount_shouldReturnCreatedStatus() throws Exception {
        when(clientService.addAccountToClient(eq("C001"), any(Account.class))).thenReturn(testAccount);

        mockMvc.perform(post("/api/client/clients/C001/accounts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testAccount)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.accountType").value("Savings"))
                .andExpect(jsonPath("$.accountStatus").value("Active"));

        verify(clientService).addAccountToClient(eq("C001"), any(Account.class));
    }

    @Test
    void addAccountToClient_withNonExistentClient_shouldReturnNotFound() throws Exception {
        when(clientService.addAccountToClient(eq("C999"), any(Account.class)))
                .thenThrow(new NoSuchElementException("Client not found"));

        mockMvc.perform(post("/api/client/clients/C999/accounts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testAccount)))
                .andExpect(status().isNotFound());

        verify(clientService).addAccountToClient(eq("C999"), any(Account.class));
    }

    @Test
    void addAccountToClient_withException_shouldReturnInternalServerError() throws Exception {
        when(clientService.addAccountToClient(eq("C001"), any(Account.class)))
                .thenThrow(new RuntimeException("Database error"));

        mockMvc.perform(post("/api/client/clients/C001/accounts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(testAccount)))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).addAccountToClient(eq("C001"), any(Account.class));
    }

    @Test
    void deleteAccountFromClient_shouldReturnOk() throws Exception {
        doNothing().when(clientService).deleteAccountFromClient("A001");

        mockMvc.perform(delete("/api/client/accounts/A001"))
                .andExpect(status().isOk())
                .andExpect(content().string("Client deleted"));

        verify(clientService).deleteAccountFromClient("A001");
    }

    @Test
    void deleteAccountFromClient_withException_shouldReturnInternalServerError() throws Exception {
        doThrow(new RuntimeException("Delete failed"))
                .when(clientService).deleteAccountFromClient("A001");

        mockMvc.perform(delete("/api/client/accounts/A001"))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Something went wrong")));

        verify(clientService).deleteAccountFromClient("A001");
    }
}
