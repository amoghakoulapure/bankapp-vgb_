package com.bankapp.model;

import java.sql.Timestamp;

/**
 * Model for a new account application submitted by a customer.
 * Maps to the `account_applications` table.
 */
public class AccountApplication {

    private int       id;
    private int       userId;
    private String    fullName;
    private String    email;
    private String    phone;
    private String    pan;
    private String    address;
    private String    accountType;   // savings | current | student | fixed
    private String    status;        // pending | approved | rejected
    private String    adminNote;
    private String    assignedAccountNumber; // 12-digit
    private Timestamp createdAt;
    private Timestamp reviewedAt;

    public AccountApplication() {}

    // ── Getters & Setters ──────────────────────────────────────
    public int getId()                              { return id; }
    public void setId(int id)                       { this.id = id; }

    public int getUserId()                          { return userId; }
    public void setUserId(int v)                    { this.userId = v; }

    public String getFullName()                     { return fullName; }
    public void setFullName(String v)               { this.fullName = v; }

    public String getEmail()                        { return email; }
    public void setEmail(String v)                  { this.email = v; }

    public String getPhone()                        { return phone; }
    public void setPhone(String v)                  { this.phone = v; }

    public String getPan()                          { return pan; }
    public void setPan(String v)                    { this.pan = v; }

    public String getAddress()                      { return address; }
    public void setAddress(String v)                { this.address = v; }

    public String getAccountType()                  { return accountType; }
    public void setAccountType(String v)            { this.accountType = v; }

    public String getStatus()                       { return status; }
    public void setStatus(String v)                 { this.status = v; }

    public String getAdminNote()                    { return adminNote; }
    public void setAdminNote(String v)              { this.adminNote = v; }

    public String getAssignedAccountNumber()        { return assignedAccountNumber; }
    public void setAssignedAccountNumber(String v)  { this.assignedAccountNumber = v; }

    public Timestamp getCreatedAt()                 { return createdAt; }
    public void setCreatedAt(Timestamp v)           { this.createdAt = v; }

    public Timestamp getReviewedAt()                { return reviewedAt; }
    public void setReviewedAt(Timestamp v)          { this.reviewedAt = v; }
}
