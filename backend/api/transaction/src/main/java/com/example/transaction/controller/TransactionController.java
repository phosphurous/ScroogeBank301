package com.example.transaction.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.example.transaction.model.Transaction;
import com.example.transaction.respository.TransactionRepository;
import com.example.transaction.service.TransactionService;

@RestController
@RequestMapping("/transactions")
public class TransactionController {

    private final TransactionRepository repository;
    private final TransactionService transactionService;

    public TransactionController(TransactionRepository repository, TransactionService transactionService) {
        this.repository = repository;
        this.transactionService = transactionService;
    }

    // FOR SFTP 
    @GetMapping("/sync")
    public ResponseEntity<String> syncTransactions() {
        //transactionService.syncTransactionsFromSftp();
        // return "SFTP sync completed!";
        try {
            transactionService.syncTransactionsFromSftp();
            return ResponseEntity.ok("SFTP sync completed!");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                // .body("SFTP sync failed: " + e.getMessage());
                .body("SFTP sync failed.");
        }
    }

    // GET all transactions
    @GetMapping
    public List<Transaction> getAll() {
        return repository.findAll();
    }

    // GET by client ID
    @GetMapping("/client/{clientId}")
    public List<Transaction> getByClient(@PathVariable String clientId) {
        return repository.findByClientId(clientId);
    }

    //Get Client By AccountID
       @GetMapping("/client/{clientId}/account/{accountId}")
    public List<Transaction> getByClientAccount(@PathVariable String clientId, @PathVariable String accountId) {
        return repository.findByClientIdAndAccountId(clientId, accountId);
    }

    // GET by transaction ID
    @GetMapping("/{id}")
    public ResponseEntity<Transaction> getById(@PathVariable String id) {
        return repository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // POST new transaction
    @PostMapping
    public Transaction create(@RequestBody Transaction transaction) {
        return repository.save(transaction);
    }

    // PUT update transaction
    @PutMapping("/{id}")
    public ResponseEntity<Transaction> update(@PathVariable String id, @RequestBody Transaction transaction) {
        return repository.findById(id)
                .map(existing -> {
                    existing.setClientId(transaction.getClientId());
                    existing.setTransaction(transaction.getTransaction());
                    existing.setAmount(transaction.getAmount());
                    existing.setDate(transaction.getDate());
                    existing.setStatus(transaction.getStatus());
                    repository.save(existing);
                    return ResponseEntity.ok(existing);
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE transaction
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable String id) {
        if (!repository.existsById(id)) return ResponseEntity.notFound().build();
        repository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}