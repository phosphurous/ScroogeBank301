package com.example.transaction.service;

import java.io.BufferedReader;
import java.math.BigDecimal;
import java.nio.file.*;
import java.time.LocalDate;
import com.jcraft.jsch.*;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.example.transaction.model.Transaction;
import com.example.transaction.model.TransactionStatus;
import com.example.transaction.model.TransactionType;
import com.example.transaction.respository.TransactionRepository;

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

  public void syncTransactionsFromSftp() {
    syncTransactionsFromSftp(sftpFileName);
  }

  public void syncTransactionsFromSftp(String fileName) {
    try {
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
      sftp.get(remoteFile, localPath.toString());

      sftp.exit();
      session.disconnect();
      System.out.println("File downloaded successfully!");

      // 3. Parse CSV and save to DB
      try (BufferedReader reader = Files.newBufferedReader(localPath)) {
        String line;
        boolean header = true;
        while ((line = reader.readLine()) != null) {
          if (header) { // skip first line
            header = false;
            continue;
          }
          String[] cols = line.split(",");
          Transaction tx = new Transaction(
              // trans_id
              cols[0],
              // client_id
              cols[1],
              // transaction D/W
              TransactionType.valueOf(cols[2]),
              // amount
              new BigDecimal(cols[3]),
              // date
              LocalDate.parse(cols[4]), 
              //status
              TransactionStatus.valueOf(cols[5].toUpperCase()),
              //account ID
              cols[6]
          );
          transactionRepository.save(tx);
          System.out.println("Saved transaction: " + tx.getId() + " | client: " + tx.getClientId());
        }
      }

      System.out.println("Transactions synced successfully!");

    } catch (Exception e) {
      e.printStackTrace();
    }
  }
}
