package com.example.transactions.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.example.transactions.model.Transaction;
import com.example.transactions.messaging.TransactionEventPublisher;
import com.example.transactions.messaging.EmailService;
import com.example.transactions.respository.TransactionRepository;
import com.example.transactions.service.TransactionService;

@RestController
@RequestMapping("/api/transactions")
public class TransactionController {

    private final TransactionRepository repository;
    private final TransactionService transactionService;
    private final TransactionEventPublisher publisher;
    private final EmailService emailService;

    @Value("${eventbridge.api.key}")
    private String expectedApiKey;

    public TransactionController(TransactionRepository repository,
                                 TransactionService transactionService,
                                 TransactionEventPublisher publisher,
                                 EmailService emailService) {
        this.repository = repository;
        this.transactionService = transactionService;
        this.publisher = publisher;
        this.emailService = emailService;
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return ResponseEntity.ok("OK");
    }


    // FOR SFTP (Manual)
    @GetMapping("/sync")
    public ResponseEntity<String> syncTransactions() {
        // transactionService.syncTransactionsFromSftp();
        // return "SFTP sync completed!";
        try {
            transactionService.syncTransactionsFromSftp();
            return ResponseEntity.ok("SFTP sync completed - Manual!");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    // .body("SFTP sync failed: " + e.getMessage());
                    .body("SFTP sync failed - Manual.");
        }
    }

    // SFTP Automated Sync w/ EventBridge
    @GetMapping("/automated-sync")
    public ResponseEntity<String> syncTransactions(@RequestHeader(value = "X-API-Key", required = false) String apiKey) {
        // Validate API key
        if (apiKey == null || !apiKey.equals(expectedApiKey)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body("Invalid or missing API Key");
        }
        
        try {
            transactionService.syncTransactionsFromSftp();
            return ResponseEntity.ok("SFTP sync completed - Automated!");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("SFTP sync failed - Automated.");
        }
    }

    // GET all transactions
    @GetMapping
    public ResponseEntity<List<Transaction>> getAll() {
        List<Transaction> transactions = repository.findAll();
        return ResponseEntity.ok(transactions);
    }

    // GET by client ID
    @GetMapping("/client/{clientId}")
    public ResponseEntity<List<Transaction>> getByClient(@PathVariable String clientId) {
        List<Transaction> transactions = repository.findByClientId(clientId);
        return ResponseEntity.ok(transactions);
    }

    // Get Client By AccountID
    @GetMapping("/client/{clientId}/account/{accountId}")
    public ResponseEntity<List<Transaction>> getByClientAccount(@PathVariable String clientId,
            @PathVariable String accountId) {
        List<Transaction> transactions = repository.findByClientIdAndAccountId(clientId, accountId);
        return ResponseEntity.ok(transactions);
    }

    // GET by transaction ID
    @GetMapping("/{id}")
    public ResponseEntity<Transaction> getById(@PathVariable UUID id) {
        return repository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // POST new transaction
    @PostMapping
    public ResponseEntity<Transaction> create(@RequestBody Transaction transaction) {
        Transaction saved = repository.save(transaction);
        publisher.publishCreated(saved);
        emailService.sendSimple(null, "Transaction Created", "Transaction created: " + saved.getId());
        return ResponseEntity.status(HttpStatus.CREATED).body(saved);
    }

    // PUT update transaction
    @PutMapping("/{id}")
    public ResponseEntity<Transaction> update(@PathVariable UUID id, @RequestBody Transaction transaction) {
        return repository.findById(id)
                .map(existing -> {
                    if (transaction.getClientId() != null) {
                        existing.setClientId(transaction.getClientId());
                    }
                    if (transaction.getTransaction() != null) {
                        existing.setTransaction(transaction.getTransaction());
                    }
                    if (transaction.getAmount() != null) {
                        existing.setAmount(transaction.getAmount());
                    }
                    if (transaction.getDate() != null) {
                        existing.setDate(transaction.getDate());
                    }
                    if (transaction.getStatus() != null) {
                        existing.setStatus(transaction.getStatus());
                    }
                    repository.save(existing);
                    publisher.publishUpdated(existing);
                    emailService.sendSimple(null, "Transaction Updated", "Transaction updated: " + existing.getId());
                    return ResponseEntity.ok(existing);
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE transaction
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable UUID id) {
        if (!repository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        repository.deleteById(id);
        publisher.publishDeleted(id);
        emailService.sendSimple(null, "Transaction Deleted", "Transaction deleted: " + id);
        return ResponseEntity.noContent().build();
    }
}