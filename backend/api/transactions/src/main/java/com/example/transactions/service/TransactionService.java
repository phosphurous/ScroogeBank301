package com.example.transactions.service;

import java.io.BufferedReader;
import java.math.BigDecimal;
import java.nio.channels.Channel;
import java.nio.file.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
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

    // 1. Connect to SFTP
    JSch jsch = new JSch();
    System.out.println("Opening Session...");
    Session session = jsch.getSession(user, host, port);
    System.out.println("Configuring credentials...");
    session.setPassword(password);
    session.setConfig("StrictHostKeyChecking", "no");
    System.out.println("Connecting to SFTP: " + host + ":" + port + "...");
    session.connect();
    System.out.println("Session connected...");

    Channel channel = session.openChannel("sftp");
    System.out.println("Channel opened...");
    channel.connect();
    System.out.println("Channel connected...");
    ChannelSftp sftp = (ChannelSftp) channel;

    // 2. Download file
    String remoteFile = remoteDirectory + "/" + fileName;
    Path localPath = Paths.get(localDirectory, fileName);
    Files.createDirectories(localPath.getParent());

    System.out.println("Downloading file: " + remoteFile + " → " + localPath + "...");
    // sftp.get(remoteFile, localPath.toString());
    try {
      sftp.get(remoteFile, localPath.toString());
      sftp.exit();
      session.disconnect();
      System.out.println("File downloaded successfully!");
    } catch (SftpException e) {
      System.err.println("Failed to download file: " + e.getMessage());
      e.printStackTrace();
    }
    // System.out.println("File downloaded successfully!");
    // sftp.get(remoteFile, localPath.toString());
    try {
      sftp.get(remoteFile, localPath.toString());
      sftp.exit();
      session.disconnect();
      System.out.println("File downloaded successfully!");
    } catch (SftpException e) {
      System.err.println("Failed to download file: " + e.getMessage());
      e.printStackTrace();
    }
    // System.out.println("File downloaded successfully!");

    // 3. Parse CSV and save to DB
    try (BufferedReader reader = Files.newBufferedReader(localPath)) {
      String line;
      boolean header = true;
      while ((line = reader.readLine()) != null) {
        // skip first line
        if (header) {
          header = false;
          continue;
        }

        String[] cols = line.split(",");

        String clientId = cols[0].trim();
        TransactionType transType = TransactionType.valueOf(cols[1].trim());
        BigDecimal amount = new BigDecimal(cols[2].trim());
        // LocalDate date = LocalDate.parse(cols[3].trim());

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("[yyyy-MM-dd][dd/M/yyyy]");
        LocalDate date = LocalDate.parse(cols[3].trim(), formatter);

        TransactionStatus status = TransactionStatus.valueOf(cols[4].trim().toUpperCase());
        String accountId = cols[5].trim();

        
        // Check if exact row exists
        Optional<Transaction> existing = transactionRepository
            .findByClientIdAndAccountIdAndDateAndAmountAndTransaction(
              clientId, accountId, date, amount, transType);
        
        if (existing.isEmpty()) {
          Transaction tx = new Transaction(clientId, transType, amount, date, status, accountId);
          transactionRepository.save(tx);
          System.out.println("Saved transaction: client: " + tx.getClientId());
        } else {
          System.out.println("Skipped duplicate: " + clientId + " | " + amount);
        }
      }
    } catch (Exception e) {
      System.err.println("Failed to parse file: " + e.getMessage());
      e.printStackTrace();
    }

    System.out.println("Transactions synced successfully!");
  }
}
