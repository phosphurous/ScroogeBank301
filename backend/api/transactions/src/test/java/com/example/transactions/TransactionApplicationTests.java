package com.example.transactions.controller;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import com.example.transactions.messaging.EmailService;
import com.example.transactions.messaging.TransactionEventPublisher;
import com.example.transactions.model.Transaction;
import com.example.transactions.model.TransactionStatus;
import com.example.transactions.model.TransactionType;
import com.example.transactions.respository.TransactionRepository;
import com.example.transactions.service.TransactionService;
import com.fasterxml.jackson.databind.ObjectMapper;

@WebMvcTest(TransactionController.class)
class TransactionControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private TransactionRepository repository;

    @MockBean
    private TransactionService transactionService;

    @MockBean
    private TransactionEventPublisher publisher;

    @MockBean
    private EmailService emailService;

    private Transaction transaction1;
    private Transaction transaction2;

    @BeforeEach
    void setUp() {
        transaction1 = new Transaction();
        transaction1.setId(1);
        transaction1.setClientId("CLIENT001");
        transaction1.setAccountId("ACC001");
        transaction1.setTransaction(TransactionType.D);
        transaction1.setAmount(new BigDecimal("100.00"));
        transaction1.setDate(LocalDate.now());
        transaction1.setStatus(TransactionStatus.COMPLETED);

        transaction2 = new Transaction();
        transaction2.setId(2);
        transaction2.setClientId("CLIENT002");
        transaction2.setAccountId("ACC002");
        transaction2.setTransaction(TransactionType.W);
        transaction2.setAmount(new BigDecimal("50.00"));
        transaction2.setDate(LocalDate.now());
        transaction2.setStatus(TransactionStatus.PENDING);
    }

    @Test
    void health_ShouldReturnOK() throws Exception {
        mockMvc.perform(get("/api/transactions/health"))
                .andExpect(status().isOk())
                .andExpect(content().string("OK"));
    }

    @Test
    void syncTransactions_Success_ShouldReturnOkMessage() throws Exception {
        doNothing().when(transactionService).syncTransactionsFromSftp();

        mockMvc.perform(get("/api/transactions/sync"))
                .andExpect(status().isOk())
                .andExpect(content().string("SFTP sync completed - Manual!"));

        verify(transactionService, times(1)).syncTransactionsFromSftp();
    }

    @Test
    void syncTransactions_Failure_ShouldReturnErrorMessage() throws Exception {
        doThrow(new RuntimeException("SFTP connection failed"))
                .when(transactionService).syncTransactionsFromSftp();

        mockMvc.perform(get("/api/transactions/sync"))
                .andExpect(status().isInternalServerError())
                .andExpect(content().string("SFTP sync failed - Manual."));

        verify(transactionService, times(1)).syncTransactionsFromSftp();
    }

    @Test
    void getAll_ShouldReturnAllTransactions() throws Exception {
        List<Transaction> transactions = Arrays.asList(transaction1, transaction2);
        when(repository.findAll()).thenReturn(transactions);

        mockMvc.perform(get("/api/transactions"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].id").value(1))
                .andExpect(jsonPath("$[0].clientId").value("CLIENT001"))
                .andExpect(jsonPath("$[1].id").value(2))
                .andExpect(jsonPath("$[1].clientId").value("CLIENT002"));

        verify(repository, times(1)).findAll();
    }

    @Test
    void getAll_EmptyList_ShouldReturnEmptyArray() throws Exception {
        when(repository.findAll()).thenReturn(Collections.emptyList());

        mockMvc.perform(get("/api/transactions"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));

        verify(repository, times(1)).findAll();
    }

    @Test
    void getByClient_ShouldReturnClientTransactions() throws Exception {
        List<Transaction> transactions = Collections.singletonList(transaction1);
        when(repository.findByClientId("CLIENT001")).thenReturn(transactions);

        mockMvc.perform(get("/api/transactions/client/CLIENT001"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].clientId").value("CLIENT001"));

        verify(repository, times(1)).findByClientId("CLIENT001");
    }

    @Test
    void getByClientAccount_ShouldReturnFilteredTransactions() throws Exception {
        List<Transaction> transactions = Collections.singletonList(transaction1);
        when(repository.findByClientIdAndAccountId("CLIENT001", "ACC001"))
                .thenReturn(transactions);

        mockMvc.perform(get("/api/transactions/client/CLIENT001/account/ACC001"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].clientId").value("CLIENT001"))
                .andExpect(jsonPath("$[0].accountId").value("ACC001"));

        verify(repository, times(1)).findByClientIdAndAccountId("CLIENT001", "ACC001");
    }

    @Test
    void getById_ExistingTransaction_ShouldReturnTransaction() throws Exception {
        when(repository.findById(1)).thenReturn(Optional.of(transaction1));

        mockMvc.perform(get("/api/transactions/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(1))
                .andExpect(jsonPath("$.clientId").value("CLIENT001"))
                .andExpect(jsonPath("$.amount").value(100.00));

        verify(repository, times(1)).findById(1);
    }

    @Test
    void getById_NonExistingTransaction_ShouldReturnNotFound() throws Exception {
        when(repository.findById(999)).thenReturn(Optional.empty());

        mockMvc.perform(get("/api/transactions/999"))
                .andExpect(status().isNotFound());

        verify(repository, times(1)).findById(999);
    }

    @Test
    void create_ValidTransaction_ShouldReturnCreatedTransaction() throws Exception {
        when(repository.save(any(Transaction.class))).thenReturn(transaction1);
        doNothing().when(publisher).publishCreated(any(Transaction.class));
        doNothing().when(emailService).sendSimple(any(), anyString(), anyString());

        mockMvc.perform(post("/api/transactions")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(transaction1)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(1))
                .andExpect(jsonPath("$.clientId").value("CLIENT001"));

        verify(repository, times(1)).save(any(Transaction.class));
        verify(publisher, times(1)).publishCreated(any(Transaction.class));
        verify(emailService, times(1)).sendSimple(eq(null), eq("Transaction Created"), anyString());
    }

    @Test
    void update_ExistingTransaction_ShouldReturnUpdatedTransaction() throws Exception {
        Transaction updateRequest = new Transaction();
        updateRequest.setClientId("CLIENT001_UPDATED");
        updateRequest.setAmount(new BigDecimal("200.00"));
        updateRequest.setStatus(TransactionStatus.COMPLETED);

        Transaction updatedTransaction = new Transaction();
        updatedTransaction.setId(1);
        updatedTransaction.setClientId("CLIENT001_UPDATED");
        updatedTransaction.setAmount(new BigDecimal("200.00"));
        updatedTransaction.setStatus(TransactionStatus.COMPLETED);

        when(repository.findById(1)).thenReturn(Optional.of(transaction1));
        when(repository.save(any(Transaction.class))).thenReturn(updatedTransaction);
        doNothing().when(publisher).publishUpdated(any(Transaction.class));
        doNothing().when(emailService).sendSimple(any(), anyString(), anyString());

        mockMvc.perform(put("/api/transactions/1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(updateRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(1))
                .andExpect(jsonPath("$.clientId").value("CLIENT001_UPDATED"))
                .andExpect(jsonPath("$.amount").value(200.00))
                .andExpect(jsonPath("$.status").value("COMPLETED"));

        verify(repository, times(1)).findById(1);
        verify(repository, times(1)).save(any(Transaction.class));
        verify(publisher, times(1)).publishUpdated(any(Transaction.class));
        verify(emailService, times(1)).sendSimple(eq(null), eq("Transaction Updated"), anyString());
    }

    @Test
    void update_PartialUpdate_ShouldUpdateOnlyProvidedFields() throws Exception {
        Transaction partialUpdate = new Transaction();
        partialUpdate.setAmount(new BigDecimal("150.00"));

        when(repository.findById(1)).thenReturn(Optional.of(transaction1));
        when(repository.save(any(Transaction.class))).thenReturn(transaction1);
        doNothing().when(publisher).publishUpdated(any(Transaction.class));
        doNothing().when(emailService).sendSimple(any(), anyString(), anyString());

        mockMvc.perform(put("/api/transactions/1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(partialUpdate)))
                .andExpect(status().isOk());

        verify(repository, times(1)).findById(1);
        verify(repository, times(1)).save(any(Transaction.class));
    }

    @Test
    void update_NonExistingTransaction_ShouldReturnNotFound() throws Exception {
        Transaction updateRequest = new Transaction();
        updateRequest.setAmount(new BigDecimal("200.00"));

        when(repository.findById(999)).thenReturn(Optional.empty());

        mockMvc.perform(put("/api/transactions/999")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(updateRequest)))
                .andExpect(status().isNotFound());

        verify(repository, times(1)).findById(999);
        verify(repository, times(0)).save(any(Transaction.class));
    }

    @Test
    void delete_ExistingTransaction_ShouldReturnNoContent() throws Exception {
        when(repository.existsById(1)).thenReturn(true);
        doNothing().when(repository).deleteById(1);
        doNothing().when(publisher).publishDeleted(anyInt());
        doNothing().when(emailService).sendSimple(any(), anyString(), anyString());

        mockMvc.perform(delete("/api/transactions/1"))
                .andExpect(status().isNoContent());

        verify(repository, times(1)).existsById(1);
        verify(repository, times(1)).deleteById(1);
        verify(publisher, times(1)).publishDeleted(1);
        verify(emailService, times(1)).sendSimple(eq(null), eq("Transaction Deleted"), anyString());
    }

    @Test
    void delete_NonExistingTransaction_ShouldReturnNotFound() throws Exception {
        when(repository.existsById(999)).thenReturn(false);

        mockMvc.perform(delete("/api/transactions/999"))
                .andExpect(status().isNotFound());

        verify(repository, times(1)).existsById(999);
        verify(repository, times(0)).deleteById(anyInt());
    }
}