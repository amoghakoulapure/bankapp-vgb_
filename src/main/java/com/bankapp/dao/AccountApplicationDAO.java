package com.bankapp.dao;

import com.bankapp.model.AccountApplication;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * AccountApplicationDAO — manages account applications from customers.
 * Admin can approve (auto-assigns 12-digit account number) or reject.
 */
public class AccountApplicationDAO {

    // ── SUBMIT APPLICATION ────────────────────────────────────

    public boolean submitApplication(AccountApplication app) throws SQLException {
        String sql = "INSERT INTO account_applications " +
                     "(user_id, full_name, email, phone, pan, address, account_type) " +
                     "VALUES (?,?,?,?,?,?,?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, app.getUserId());
            ps.setString(2, app.getFullName());
            ps.setString(3, app.getEmail());
            ps.setString(4, app.getPhone());
            ps.setString(5, app.getPan().toUpperCase().trim());
            ps.setString(6, app.getAddress());
            ps.setString(7, app.getAccountType());
            return ps.executeUpdate() > 0;
        }
    }

    // ── GET ALL (admin view) ──────────────────────────────────

    public List<AccountApplication> getAllApplications() throws SQLException {
        String sql = "SELECT * FROM account_applications ORDER BY created_at DESC";
        return fetchList(sql);
    }

    // ── GET BY STATUS ─────────────────────────────────────────

    public List<AccountApplication> getByStatus(String status) throws SQLException {
        String sql = "SELECT * FROM account_applications WHERE status = ? ORDER BY created_at DESC";
        List<AccountApplication> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── GET BY USER ───────────────────────────────────────────

    public List<AccountApplication> getByUserId(int userId) throws SQLException {
        String sql = "SELECT * FROM account_applications WHERE user_id = ? ORDER BY created_at DESC";
        List<AccountApplication> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── GET BY ID ─────────────────────────────────────────────

    public AccountApplication getById(int id) throws SQLException {
        String sql = "SELECT * FROM account_applications WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // ── APPROVE ───────────────────────────────────────────────
    // Generates a unique 12-digit account number, approves the application,
    // and also inserts a new row in the `accounts` table.

    public String approveApplication(int appId, String adminNote) throws SQLException {
        String accountNumber = generateNext12DigitNumber();

        String updateApp = "UPDATE account_applications " +
                           "SET status='approved', admin_note=?, " +
                           "    assigned_account_number=?, reviewed_at=NOW() " +
                           "WHERE id=?";
        String insertAcc = "INSERT INTO accounts (account_number, holder_name, email, phone, balance, account_type) " +
                           "SELECT ?, full_name, email, phone, 0.00, account_type " +
                           "FROM account_applications WHERE id=?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(updateApp)) {
                    ps.setString(1, adminNote != null ? adminNote : "Application approved.");
                    ps.setString(2, accountNumber);
                    ps.setInt(3, appId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(insertAcc)) {
                    ps.setString(1, accountNumber);
                    ps.setInt(2, appId);
                    ps.executeUpdate();
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
        return accountNumber;
    }

    // ── REJECT ────────────────────────────────────────────────

    public boolean rejectApplication(int appId, String adminNote) throws SQLException {
        String sql = "UPDATE account_applications " +
                     "SET status='rejected', admin_note=?, reviewed_at=NOW() " +
                     "WHERE id=?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, adminNote != null ? adminNote : "Application rejected.");
            ps.setInt(2, appId);
            return ps.executeUpdate() > 0;
        }
    }

    // ── COUNT PENDING ─────────────────────────────────────────

    public int countPending() throws SQLException {
        String sql = "SELECT COUNT(*) FROM account_applications WHERE status='pending'";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    // ── GENERATE 12-DIGIT ACCOUNT NUMBER ─────────────────────
    // Format: 12 digits starting from 100000000001

    private String generateNext12DigitNumber() throws SQLException {
        // Get max from both existing accounts and approved applications
        String sql = "SELECT GREATEST(" +
                     "  COALESCE((SELECT MAX(CAST(account_number AS BIGINT)) FROM accounts " +
                     "            WHERE account_number ~ '^[0-9]{12}$'), 100000000000)," +
                     "  COALESCE((SELECT MAX(CAST(assigned_account_number AS BIGINT)) FROM account_applications " +
                     "            WHERE assigned_account_number IS NOT NULL " +
                     "            AND assigned_account_number ~ '^[0-9]{12}$'), 100000000000)" +
                     ") + 1";

        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) {
                long next = rs.getLong(1);
                return String.valueOf(next);
            }
        }
        return "100000000001";
    }

    // ── HELPER ────────────────────────────────────────────────

    private List<AccountApplication> fetchList(String sql) throws SQLException {
        List<AccountApplication> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    private AccountApplication mapRow(ResultSet rs) throws SQLException {
        AccountApplication a = new AccountApplication();
        a.setId(rs.getInt("id"));
        a.setUserId(rs.getInt("user_id"));
        a.setFullName(rs.getString("full_name"));
        a.setEmail(rs.getString("email"));
        a.setPhone(rs.getString("phone"));
        a.setPan(rs.getString("pan"));
        a.setAddress(rs.getString("address"));
        a.setAccountType(rs.getString("account_type"));
        a.setStatus(rs.getString("status"));
        a.setAdminNote(rs.getString("admin_note"));
        a.setAssignedAccountNumber(rs.getString("assigned_account_number"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        a.setReviewedAt(rs.getTimestamp("reviewed_at"));
        return a;
    }
}
