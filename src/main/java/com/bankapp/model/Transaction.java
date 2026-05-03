package com.bankapp.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model class representing a bank Transaction.
 * Maps to the `transactions` table in the database.
 */
public class Transaction {

    private int id;
    private int accountId;
    private String accountNumber;   // joined from accounts table for display
    private String holderName;      // joined from accounts table for display
    private String txnType;         // "credit" or "debit"
    private BigDecimal amount;
    private String description;
    private String paymentMode;     // upi | neft | rtgs | imps | card | digital_transfer | cash
    private String referenceNumber; // auto-generated TXN-...
    private Timestamp createdAt;
    // Transfer-specific fields (nullable for non-transfer transactions)
    private String beneficiaryAccount;
    private String beneficiaryIfsc;
    private String beneficiaryName;
    private String transferType;    // "internal" | "external" | null

    public Transaction() {}

    public Transaction(int accountId, String txnType, BigDecimal amount, String description, String paymentMode) {
        this.accountId   = accountId;
        this.txnType     = txnType;
        this.amount      = amount;
        this.description = description;
        this.paymentMode = paymentMode;
    }

    // ── Getters & Setters ──────────────────────────────────────────────────

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getAccountId() { return accountId; }
    public void setAccountId(int accountId) { this.accountId = accountId; }

    public String getAccountNumber() { return accountNumber; }
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }

    public String getHolderName() { return holderName; }
    public void setHolderName(String holderName) { this.holderName = holderName; }

    public String getTxnType() { return txnType; }
    public void setTxnType(String txnType) { this.txnType = txnType; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getPaymentMode() { return paymentMode; }
    public void setPaymentMode(String paymentMode) { this.paymentMode = paymentMode; }

    public String getReferenceNumber() { return referenceNumber; }
    public void setReferenceNumber(String referenceNumber) { this.referenceNumber = referenceNumber; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getBeneficiaryAccount() { return beneficiaryAccount; }
    public void setBeneficiaryAccount(String beneficiaryAccount) { this.beneficiaryAccount = beneficiaryAccount; }

    public String getBeneficiaryIfsc() { return beneficiaryIfsc; }
    public void setBeneficiaryIfsc(String beneficiaryIfsc) { this.beneficiaryIfsc = beneficiaryIfsc; }

    public String getBeneficiaryName() { return beneficiaryName; }
    public void setBeneficiaryName(String beneficiaryName) { this.beneficiaryName = beneficiaryName; }

    public String getTransferType() { return transferType; }
    public void setTransferType(String transferType) { this.transferType = transferType; }

    @Override
    public String toString() {
        return "Transaction{id=" + id + ", accountId=" + accountId
                + ", txnType='" + txnType + "', amount=" + amount + "}";
    }
}
