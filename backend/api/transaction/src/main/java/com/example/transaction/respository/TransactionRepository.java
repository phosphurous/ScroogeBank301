package com.example.transaction.respository;
import org.springframework.data.jpa.repository.JpaRepository;
import com.example.transaction.model.Transaction;

import java.util.List;

public interface TransactionRepository extends JpaRepository<Transaction, String> {
    List<Transaction> findByClientId(String clientId);
    List<Transaction> findByClientIdAndAccountId(String clientId, String accountId);
}