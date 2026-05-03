package com.bankapp.dao;

import com.bankapp.model.Account;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * AccountDAO — data-access object for the `accounts` table.
 * All methods use try-with-resources to ensure connections are closed.
 */
public class AccountDAO {

    // ── CREATE ────────────────────────────────────────────────────────────

    public boolean createAccount(Account account) throws SQLException {
        // Auto-generate 12-digit numeric account number if not set
        if (account.getAccountNumber() == null || account.getAccountNumber().isEmpty()) {
            account.setAccountNumber(generateAccountNumber());
        }
        String sql = "INSERT INTO accounts " +
                     "(account_number, holder_name, email, phone, balance, account_type) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, account.getAccountNumber());
            ps.setString(2, account.getHolderName());
            ps.setString(3, account.getEmail());
            ps.setString(4, account.getPhone());
            ps.setBigDecimal(5, account.getBalance());
            ps.setString(6, account.getAccountType());

            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Generates the next unique 12-digit numeric account number.
     * Format: 100000000001, 100000000002, ...
     */
    public String generateAccountNumber() throws SQLException {
        String sql = "SELECT COALESCE(MAX(CAST(account_number AS BIGINT)), 100000000000) + 1 " +
                     "FROM accounts WHERE account_number ~ '^[0-9]{12}$'";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return String.valueOf(rs.getLong(1));
        }
        return "100000000001";
    }

    // ── READ ALL ──────────────────────────────────────────────────────────

    public List<Account> getAllAccounts() throws SQLException {
        String sql = "SELECT * FROM accounts ORDER BY created_at DESC";
        List<Account> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── READ BY ID ────────────────────────────────────────────────────────

    public Account getAccountById(int id) throws SQLException {
        String sql = "SELECT * FROM accounts WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // ── READ BY ACCOUNT NUMBER ────────────────────────────────────────────

    public Account getAccountByNumber(String accountNumber) throws SQLException {
        String sql = "SELECT * FROM accounts WHERE account_number = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, accountNumber);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // ── READ BY EMAIL ─────────────────────────────────────────────────────

    /**
     * Returns all accounts whose email matches the given address (case-insensitive).
     * Used by the customer portal to find accounts belonging to a logged-in customer.
     */
    public List<Account> getAccountsByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM accounts WHERE LOWER(email) = LOWER(?) ORDER BY created_at DESC";
        List<Account> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── SEARCH ────────────────────────────────────────────────────────────

    public List<Account> searchAccounts(String query) throws SQLException {
        String sql = "SELECT * FROM accounts " +
                     "WHERE holder_name ILIKE ? OR account_number ILIKE ? OR email ILIKE ? " +
                     "ORDER BY created_at DESC";
        String pattern = "%" + query + "%";
        List<Account> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, pattern);
            ps.setString(2, pattern);
            ps.setString(3, pattern);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── UPDATE ────────────────────────────────────────────────────────────

    public boolean updateAccount(Account account) throws SQLException {
        String sql = "UPDATE accounts SET holder_name=?, email=?, phone=?, " +
                     "balance=?, account_type=? WHERE id=?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, account.getHolderName());
            ps.setString(2, account.getEmail());
            ps.setString(3, account.getPhone());
            ps.setBigDecimal(4, account.getBalance());
            ps.setString(5, account.getAccountType());
            ps.setInt(6, account.getId());

            return ps.executeUpdate() > 0;
        }
    }

    // ── DELETE ────────────────────────────────────────────────────────────

    public boolean deleteAccount(int id) throws SQLException {
        String sql = "DELETE FROM accounts WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    // ── DASHBOARD STATS ───────────────────────────────────────────────────

    public int getTotalAccounts() throws SQLException {
        String sql = "SELECT COUNT(*) FROM accounts";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public BigDecimal getTotalBalance() throws SQLException {
        String sql = "SELECT COALESCE(SUM(balance), 0) FROM accounts";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    // ── HELPER ───────────────────────────────────────────────────────────

    private Account mapRow(ResultSet rs) throws SQLException {
        Account a = new Account();
        a.setId(rs.getInt("id"));
        a.setAccountNumber(rs.getString("account_number"));
        a.setHolderName(rs.getString("holder_name"));
        a.setEmail(rs.getString("email"));
        a.setPhone(rs.getString("phone"));
        a.setBalance(rs.getBigDecimal("balance"));
        a.setAccountType(rs.getString("account_type"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        return a;
    }
}
