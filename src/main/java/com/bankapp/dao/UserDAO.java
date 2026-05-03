package com.bankapp.dao;

import com.bankapp.model.User;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.*;

/**
 * UserDAO — manages customer registration and login.
 */
public class UserDAO {

    // ── REGISTER ──────────────────────────────────────────────

    public boolean registerUser(User user, String plainPassword) throws SQLException {
        // Hash password with BCrypt
        String hash = BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
        user.setPasswordHash(hash);

        String sql = "INSERT INTO users (full_name, email, phone, pan, password_hash) VALUES (?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail().toLowerCase().trim());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getPan().toUpperCase().trim());
            ps.setString(5, hash);
            return ps.executeUpdate() > 0;
        }
    }

    // ── LOGIN ─────────────────────────────────────────────────

    /**
     * Authenticates a user by email + plaintext password.
     * Returns the User object on success, null on failure.
     */
    public User login(String email, String plainPassword) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email.toLowerCase().trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password_hash");
                    if (BCrypt.checkpw(plainPassword, storedHash)) {
                        return mapRow(rs);
                    }
                }
            }
        }
        return null; // invalid credentials
    }

    // ── FIND BY EMAIL ─────────────────────────────────────────

    public User findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email.toLowerCase().trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // ── FIND BY ID ────────────────────────────────────────────

    public User findById(int id) throws SQLException {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    // ── HELPER ────────────────────────────────────────────────

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setPan(rs.getString("pan"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}
