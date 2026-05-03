package com.bankapp.model;

import java.sql.Timestamp;

/**
 * Model for a registered customer (portal user).
 * Maps to the `users` table.
 */
public class User {

    private int id;
    private String fullName;
    private String email;
    private String phone;
    private String pan;
    private String passwordHash;
    private Timestamp createdAt;

    public User() {}

    public User(String fullName, String email, String phone, String pan, String passwordHash) {
        this.fullName     = fullName;
        this.email        = email;
        this.phone        = phone;
        this.pan          = pan;
        this.passwordHash = passwordHash;
    }

    public int getId()                       { return id; }
    public void setId(int id)                { this.id = id; }

    public String getFullName()              { return fullName; }
    public void setFullName(String v)        { this.fullName = v; }

    public String getEmail()                 { return email; }
    public void setEmail(String v)           { this.email = v; }

    public String getPhone()                 { return phone; }
    public void setPhone(String v)           { this.phone = v; }

    public String getPan()                   { return pan; }
    public void setPan(String v)             { this.pan = v; }

    public String getPasswordHash()          { return passwordHash; }
    public void setPasswordHash(String v)    { this.passwordHash = v; }

    public Timestamp getCreatedAt()          { return createdAt; }
    public void setCreatedAt(Timestamp v)    { this.createdAt = v; }
}
