package com.bankapp.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model class representing a Bank Account entity.
 * Maps to the `accounts` table in the database.
 */
public class Account {

    private int id;
    private String accountNumber;
    private String holderName;
    private String email;
    private String phone;
    private BigDecimal balance;
    private String accountType;   // savings, current, fixed
    private Timestamp createdAt;

    public Account() {}

    public Account(String accountNumber, String holderName, String email,
                   String phone, BigDecimal balance, String accountType) {
        this.accountNumber = accountNumber;
        this.holderName    = holderName;
        this.email         = email;
        this.phone         = phone;
        this.balance       = balance;
        this.accountType   = accountType;
    }

    // ── Getters & Setters ──────────────────────────────────────────────────

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getAccountNumber() { return accountNumber; }
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }

    public String getHolderName() { return holderName; }
    public void setHolderName(String holderName) { this.holderName = holderName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public BigDecimal getBalance() { return balance; }
    public void setBalance(BigDecimal balance) { this.balance = balance; }

    public String getAccountType() { return accountType; }
    public void setAccountType(String accountType) { this.accountType = accountType; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    @Override
    public String toString() {
        return "Account{id=" + id + ", accountNumber='" + accountNumber
                + "', holderName='" + holderName + "', balance=" + balance + "}";
    }
}
