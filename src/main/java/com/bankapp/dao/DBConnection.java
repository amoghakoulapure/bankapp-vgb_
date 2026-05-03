package com.bankapp.dao;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * DBConnection — utility for getting a JDBC Connection.
 *
 * Priority order for credentials:
 *   1. System environment variables: DB_URL, DB_USER, DB_PASSWORD  ← cloud deployment
 *   2. db.properties file on classpath                              ← local development
 *
 * This allows Railway / Render / Heroku to inject credentials via env vars
 * without touching source code or committing secrets.
 */
public class DBConnection {

    private static final String dbUrl;
    private static final String dbUser;
    private static final String dbPassword;

    static {
        // ── 1. Try environment variables first (cloud deployment) ──────────
        String envUrl  = System.getenv("DB_URL");
        String envUser = System.getenv("DB_USER");
        String envPass = System.getenv("DB_PASSWORD");

        if (envUrl != null && !envUrl.isBlank()) {
            // Cloud mode — use env vars
            dbUrl      = envUrl;
            dbUser     = (envUser != null) ? envUser : "postgres";
            dbPassword = (envPass != null) ? envPass : "";
        } else {
            // ── 2. Fall back to db.properties (local development) ──────────
            Properties props = new Properties();
            try (InputStream in = DBConnection.class.getClassLoader()
                    .getResourceAsStream("db.properties")) {
                if (in == null) {
                    throw new RuntimeException(
                        "No DB_URL env var set AND db.properties not found. " +
                        "Set DB_URL / DB_USER / DB_PASSWORD env vars, " +
                        "or create src/main/resources/db.properties.");
                }
                props.load(in);
            } catch (IOException e) {
                throw new RuntimeException("Failed to load db.properties: " + e.getMessage(), e);
            }
            dbUrl      = props.getProperty("db.url");
            dbUser     = props.getProperty("db.user");
            dbPassword = props.getProperty("db.password");
        }

        // ── Load JDBC driver ───────────────────────────────────────────────
        try {
            if (dbUrl != null && dbUrl.contains("postgresql")) {
                Class.forName("org.postgresql.Driver");
            } else if (dbUrl != null && dbUrl.contains("mysql")) {
                Class.forName("com.mysql.cj.jdbc.Driver");
            }
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("JDBC driver not found: " + e.getMessage(), e);
        }
    }

    /**
     * Returns a new JDBC Connection.
     * Caller is responsible for closing it (use try-with-resources).
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(dbUrl, dbUser, dbPassword);
    }

    // prevent instantiation
    private DBConnection() {}
}
