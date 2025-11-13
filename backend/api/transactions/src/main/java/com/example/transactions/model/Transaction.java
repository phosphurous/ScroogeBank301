package com.example.transactions.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "transactions")
public class Transaction {

    @Id
    @Column(name = "trans_id", nullable = false, columnDefinition = "uuid")
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "client_id", nullable = false, length = 64)
    private String clientId;

    // Store as single-letter enum: 
    //"D" or "W"
    @Enumerated(EnumType.STRING)
    @Column(name = "transaction", length = 1, nullable = false)
    private TransactionType transaction;

    // use BD coz more accurate/precise. 
    //using double/float will introduce rounding error such as 
    //0.1+0.2 = 0.30.....04 ==> Error (binary)
    @Column(name = "amount", precision = 19, scale = 4, nullable = false)
    private BigDecimal amount;

    //LocalDate as time-of-day isn't required. 
    //If need time, use LocalDateTime.
    @Column(name = "date", nullable = false)
    private LocalDate date;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", length = 16, nullable = false)
     // COMPLETED / PENDING / FAILED
    private TransactionStatus status;

    @Column(name = "account_id", nullable = false, length = 64)
    private String accountId;

    public Transaction() {
    }

    public Transaction(String clientId, TransactionType transaction, BigDecimal amount, LocalDate date,
        TransactionStatus status, String accountId) {
      this.clientId = clientId;
      this.transaction = transaction;
      this.amount = amount;
      this.date = date;
      this.status = status;
      this.accountId = accountId;
    }

    public UUID getId() {
      return id;
    }

    public void setId(UUID id) {
      this.id = id;
    }
    
    public String getClientId() {
      return clientId;
    }

    public void setClientId(String clientId) {
      this.clientId = clientId;
    }

    public TransactionType getTransaction() {
      return transaction;
    }

    public void setTransaction(TransactionType transaction) {
      this.transaction = transaction;
    }

    public BigDecimal getAmount() {
      return amount;
    }

    public void setAmount(BigDecimal amount) {
      this.amount = amount;
    }

    public LocalDate getDate() {
      return date;
    }

    public String getAccountId() {
      return accountId;
    }


    public void setAccountId(String accountId) {
      this.accountId = accountId;
    }


    public void setDate(LocalDate date) {
      this.date = date;
    }

    public TransactionStatus getStatus() {
      return status;
    }

    public void setStatus(TransactionStatus status) {
      this.status = status;
    }
    
}
