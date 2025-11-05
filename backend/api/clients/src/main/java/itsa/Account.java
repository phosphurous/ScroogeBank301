package itsa;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;

import java.time.LocalDate;
import com.fasterxml.jackson.annotation.JsonBackReference;

@Entity
public class Account {

    @Id
    private String accountId; 

    // Many accounts belong to one client
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "clientId", nullable = false)  // Client ID
    @JsonBackReference
    private Client client;

    @NotNull(message = "accountType is required")
	@NotBlank(message = "accountType is required")
    private String accountType;   // e.g., Savings, Checking, Business

    @NotNull(message = "accountStatus is required")
	@NotBlank(message = "accountStatus is required")
    private String accountStatus; // e.g., Active, Inactive, Pending

    @NotNull(message = "openingDate is required")
    private LocalDate openingDate;    // Date when account was opened

    @NotNull(message = "initialDeposit is required")
    private Double initialDeposit;    // Initial deposit amount

    @NotNull(message = "currency is required")
	@NotBlank(message = "currency is required")
    private String currency;          // e.g., SGD

    @NotNull(message = "branchId is required")
	@NotBlank(message = "branchId is required")
    private String branchId;          // Identifier for branch

    public Account() {}

    public Account(String accountId, String accountType, String accountStatus, LocalDate openingDate,
                   Double initialDeposit, String currency, String branchId) {
        this.accountId = accountId;
        this.accountType = accountType;
        this.accountStatus = accountStatus;
        this.openingDate = openingDate;
        this.initialDeposit = initialDeposit;
        this.currency = currency;
        this.branchId = branchId;
    }

    public String getAccountId() {
        return accountId;
    }

    public void setAccountId(String accountId) {
        this.accountId = accountId;
    }

    public Client getClient() {
        return client;
    }
    public void setClient(Client client) {
        this.client = client;
    }

    public String getAccountType() {
        return accountType;
    }
    public void setAccountType(String accountType) {
        this.accountType = accountType;
    }

    public String getAccountStatus() {
        return accountStatus;
    }
    public void setAccountStatus(String accountStatus) {
        this.accountStatus = accountStatus;
    }

    public LocalDate getOpeningDate() {
        return openingDate;
    }
    public void setOpeningDate(LocalDate openingDate) {
        this.openingDate = openingDate;
    }

    public Double getInitialDeposit() {
        return initialDeposit;
    }
    public void setInitialDeposit(Double initialDeposit) {
        this.initialDeposit = initialDeposit;
    }

    public String getCurrency() {
        return currency;
    }
    public void setCurrency(String currency) {
        this.currency = currency;
    }

    public String getBranchId() {
        return branchId;
    }
    public void setBranchId(String branchId) {
        this.branchId = branchId;
    }
}
