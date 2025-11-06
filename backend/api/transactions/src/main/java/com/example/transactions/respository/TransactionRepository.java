package com.example.transactions.respository;
import org.springframework.data.jpa.repository.JpaRepository;
import com.example.transactions.model.Transaction;
import com.example.transactions.model.TransactionType;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface TransactionRepository extends JpaRepository<Transaction, Integer> {
    List<Transaction> findByClientId(String clientId);
    List<Transaction> findByClientIdAndAccountId(String clientId, String accountId);

    Optional<Transaction> findByClientIdAndAccountIdAndDateAndAmountAndTransaction(
    String clientId, String accountId, LocalDate date, BigDecimal amount, TransactionType transaction);
}