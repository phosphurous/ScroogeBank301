package com.example.transactions.service;

import java.io.BufferedReader;
import java.math.BigDecimal;
import java.nio.file.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Optional;

import com.jcraft.jsch.*;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.example.transactions.model.Transaction;
import com.example.transactions.model.TransactionStatus;
import com.example.transactions.model.TransactionType;
import com.example.transactions.respository.TransactionRepository;

@Service
public class TransactionService {
  private final TransactionRepository transactionRepository;

  @Value("${SFTP_HOST}")
  private String host;

  @Value("${SFTP_PORT}")
  private int port;

  @Value("${SFTP_USER}")
  private String user;

  @Value("${SFTP_PASSWORD}")
  private String password;

  @Value("${SFTP_REMOTE_DIRECTORY}")
  private String remoteDirectory;

  @Value("${SFTP_LOCAL_DIRECTORY}")
  private String localDirectory;

  @Value("${SFTP_FILENAME}")
  private String sftpFileName;

  public TransactionService(TransactionRepository transactionRepository) {
    this.transactionRepository = transactionRepository;
  }

  public void syncTransactionsFromSftp() throws Exception {
    syncTransactionsFromSftp(sftpFileName);
  }

  public void syncTransactionsFromSftp(String fileName) throws Exception {
    int maxRetries = 3;
    int retryDelayMs = 3000;

    ChannelSftp sftp = null;
    Session session = null;

    try {
      // 1. Connect (with retry)
      sftp = connectSftpWithRetry(user, host, port, password, maxRetries, retryDelayMs);
      session = sftp.getSession();

      // 2. Download file
      String remoteFile = remoteDirectory + "/" + fileName;
      Path localPath = Paths.get(localDirectory, fileName);
      Files.createDirectories(localPath.getParent());
      System.out.println("Downloading file: " + remoteFile + " → " + localPath + "...");
      sftp.get(remoteFile, localPath.toString());
      System.out.println("File downloaded successfully!");

      // 3. Parse CSV and store in DB
      try (BufferedReader reader = Files.newBufferedReader(localPath)) {
        String line;
        boolean header = true;
        while ((line = reader.readLine()) != null) {
          if (header) {
            header = false;
            continue;
          }
          // skip empty lines
          if (line.trim().isEmpty()) {
            continue;
          }

          String[] cols = line.split(",");
          if (cols.length < 6) {
            System.out.println("Skipped row: not enough columns");
            continue;
          }

          String clientId = cols[0].trim();
          if (clientId.isEmpty() || !clientId.matches("[0-9a-fA-F\\-]{36}")) {
            System.out.println("Skipped row: invalid clientId. Not valid UUID format -> " + clientId);
            continue;
          }

          TransactionType transType;
          try {
            transType = TransactionType.valueOf(cols[1].trim());
          } catch (IllegalArgumentException e) {
            System.out.println("Skipped row: invalid TransactionType -> " + cols[1].trim());
            continue;
          }

          BigDecimal amount;
          try {
            amount = new BigDecimal(cols[2].trim());
          } catch (NumberFormatException e) {
            System.out.println("Skipped row: invalid amount -> " + cols[2].trim());
            continue;
          }

          LocalDate date;
          try {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("[yyyy-MM-dd][dd/M/yyyy]");
            date = LocalDate.parse(cols[3].trim(), formatter);
          } catch (DateTimeParseException e) {
            System.out.println("Skipped row: invalid date -> " + cols[3].trim());
            continue;
          }

          TransactionStatus status;
          try {
            status = TransactionStatus.valueOf(cols[4].trim().toUpperCase());
          } catch (IllegalArgumentException e) {
            System.out.println("Skipped row: invalid TransactionStatus -> " + cols[4].trim());
            continue;
          }

          String accountId = cols[5].trim();
          if (accountId.isEmpty() || !accountId.matches("[0-9a-fA-F\\-]{36}")) {
            System.out.println("Skipped row: invalid accountId. Not valid UUID format -> " + accountId);
            continue;
          }

          Optional<Transaction> existing = transactionRepository
              .findByClientIdAndAccountIdAndDateAndAmountAndTransaction(clientId, accountId, date, amount, transType);

          if (existing.isEmpty()) {
            Transaction tx = new Transaction(clientId, transType, amount, date, status, accountId);
            transactionRepository.save(tx);
            System.out.println("Saved transaction: clientId " + tx.getClientId());
          } else {
            System.out.println("Skipped duplicate: " + clientId);
          }
        }
      }
      System.out.println("Transactions synced successfully!");

    } catch (Exception e) {
      System.err.println("syncTransactionsFromSftp failed: " + e.getMessage());
      // e.printStackTrace();
      throw e;
    } finally {
      if (sftp != null && sftp.isConnected()) {
        sftp.exit();
      }
      if (session != null && session.isConnected()) {
        session.disconnect();
      }

      System.out.println("SFTP session closed.");
    }
  }

  private ChannelSftp connectSftpWithRetry(String user, String host, int port, String password, int maxRetries,
      int retryDelayMs) throws Exception {
    JSch jsch = new JSch();
    Session session = null;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        System.out.println("Attempt " + attempt + ": Connecting to SFTP " + host + ":" + port + "...");
        session = jsch.getSession(user, host, port);
        session.setPassword(password);
        session.setConfig("StrictHostKeyChecking", "no");
        session.connect(10000);
        System.out.println("Session connected");

        Channel channel = session.openChannel("sftp");
        channel.connect(5000);
        System.out.println("SFTP channel connected");
        return (ChannelSftp) channel;

      } catch (JSchException e) {
        System.err.println("Attempt " + attempt + " failed: " + e.getMessage());
        if (attempt < maxRetries) {
          System.out.println("Retrying in " + (retryDelayMs / 1000) + " seconds...");
          Thread.sleep(retryDelayMs);
        } 
      }
    }
    throw new Exception("Failed to connect to SFTP after " + maxRetries + " attempts.");
  }
}