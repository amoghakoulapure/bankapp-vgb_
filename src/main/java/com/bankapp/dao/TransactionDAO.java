package com.bankapp.dao;

import com.bankapp.model.Account;
import com.bankapp.model.Transaction;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * TransactionDAO — data-access object for the `transactions` table.
 * Also updates the account balance atomically within a transaction.
 */
public class TransactionDAO {

    // ── ADD TRANSACTION (credit/debit) ────────────────────────────────────

    /**
     * Inserts a transaction and updates the account balance in one DB transaction.
     * Returns false (and rolls back) if a debit would make balance negative.
     */
    public boolean addTransaction(Transaction txn) throws SQLException {
        String refNum     = generateRef();
        String insertSql  = "INSERT INTO transactions (account_id, txn_type, amount, description, payment_mode, reference_number) VALUES (?,?,?,?,?,?)";
        String balanceSql = "UPDATE accounts SET balance = balance + ? WHERE id = ?";
        String checkSql   = "SELECT balance FROM accounts WHERE id = ?";
        // beneficiary fields are not used in plain credit/debit
        txn.setReferenceNumber(refNum);

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Check sufficient balance for debit
                if ("debit".equalsIgnoreCase(txn.getTxnType())) {
                    try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                        ps.setInt(1, txn.getAccountId());
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                BigDecimal current = rs.getBigDecimal("balance");
                                if (current.compareTo(txn.getAmount()) < 0) {
                                    conn.rollback();
                                    return false; // insufficient funds
                                }
                            }
                        }
                    }
                }

                // Insert transaction record
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, txn.getAccountId());
                    ps.setString(2, txn.getTxnType());
                    ps.setBigDecimal(3, txn.getAmount());
                    ps.setString(4, txn.getDescription());
                    ps.setString(5, txn.getPaymentMode() != null ? txn.getPaymentMode() : "cash");
                    ps.setString(6, refNum);
                    ps.executeUpdate();
                }

                // Update account balance
                BigDecimal delta = "credit".equalsIgnoreCase(txn.getTxnType())
                        ? txn.getAmount()
                        : txn.getAmount().negate();

                try (PreparedStatement ps = conn.prepareStatement(balanceSql)) {
                    ps.setBigDecimal(1, delta);
                    ps.setInt(2, txn.getAccountId());
                    ps.executeUpdate();
                }

                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // ── TRANSFER FUNDS ────────────────────────────────────────────────────

    /**
     * Atomically transfers {@code amount} from {@code fromAccountId} to the account
     * identified by {@code toAccountNumber} (if it exists in this bank — internal).
     * If the beneficiary account is not found in the DB the transfer is recorded as
     * an external outgoing debit only (no credit happens).
     *
     * @return "SUCCESS"            – transfer executed
     *         "INSUFFICIENT_FUNDS" – sender balance too low
     *         "SENDER_NOT_FOUND"   – fromAccountId doesn't exist
     */
    public String transferFunds(int fromAccountId, String toAccountNumber,
                                String ifscCode, String beneficiaryName,
                                BigDecimal amount, String paymentMode) throws SQLException {

        String checkSenderSql  = "SELECT balance FROM accounts WHERE id = ?";
        String checkReceiverSql= "SELECT id FROM accounts WHERE account_number = ?";
        String debitInsertSql  = "INSERT INTO transactions (account_id, txn_type, amount, description, payment_mode, reference_number, beneficiary_account, beneficiary_ifsc, beneficiary_name, transfer_type) VALUES (?,?,?,?,?,?,?,?,?,?)";
        String creditInsertSql = "INSERT INTO transactions (account_id, txn_type, amount, description, payment_mode, reference_number, beneficiary_account, beneficiary_ifsc, beneficiary_name, transfer_type) VALUES (?,?,?,?,?,?,?,?,?,?)";
        String debitBalSql     = "UPDATE accounts SET balance = balance - ? WHERE id = ?";
        String creditBalSql    = "UPDATE accounts SET balance = balance + ? WHERE id = ?";

        String refNum = generateRef();

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Verify sender exists and has enough balance
                BigDecimal senderBalance;
                try (PreparedStatement ps = conn.prepareStatement(checkSenderSql)) {
                    ps.setInt(1, fromAccountId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { conn.rollback(); return "SENDER_NOT_FOUND"; }
                        senderBalance = rs.getBigDecimal("balance");
                    }
                }
                if (senderBalance.compareTo(amount) < 0) {
                    conn.rollback();
                    return "INSUFFICIENT_FUNDS";
                }

                // 2. Find receiver (internal transfer?)
                Integer receiverAccountId = null;
                try (PreparedStatement ps = conn.prepareStatement(checkReceiverSql)) {
                    ps.setString(1, toAccountNumber);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) receiverAccountId = rs.getInt("id");
                    }
                }
                String transferType = (receiverAccountId != null) ? "internal" : "external";

                // 3. Debit sender
                String debitDesc = "Transfer to " + beneficiaryName + " [" + toAccountNumber + "]";
                try (PreparedStatement ps = conn.prepareStatement(debitInsertSql)) {
                    ps.setInt(1, fromAccountId);
                    ps.setString(2, "debit");
                    ps.setBigDecimal(3, amount);
                    ps.setString(4, debitDesc);
                    ps.setString(5, paymentMode != null ? paymentMode : "neft");
                    ps.setString(6, refNum);
                    ps.setString(7, toAccountNumber);
                    ps.setString(8, ifscCode);
                    ps.setString(9, beneficiaryName);
                    ps.setString(10, transferType);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(debitBalSql)) {
                    ps.setBigDecimal(1, amount);
                    ps.setInt(2, fromAccountId);
                    ps.executeUpdate();
                }

                // 4. Credit receiver (internal only)
                if (receiverAccountId != null) {
                    // get sender account number for the credit description
                    String senderAccNum = "";
                    String senderNameSql = "SELECT account_number, holder_name FROM accounts WHERE id = ?";
                    try (PreparedStatement ps = conn.prepareStatement(senderNameSql)) {
                        ps.setInt(1, fromAccountId);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) senderAccNum = rs.getString("account_number") + " / " + rs.getString("holder_name");
                        }
                    }
                    String creditDesc = "Transfer from " + senderAccNum + " [Ref: " + refNum + "]";
                    try (PreparedStatement ps = conn.prepareStatement(creditInsertSql)) {
                        ps.setInt(1, receiverAccountId);
                        ps.setString(2, "credit");
                        ps.setBigDecimal(3, amount);
                        ps.setString(4, creditDesc);
                        ps.setString(5, paymentMode != null ? paymentMode : "neft");
                        ps.setString(6, refNum + "-CR");
                        ps.setString(7, toAccountNumber);
                        ps.setString(8, ifscCode);
                        ps.setString(9, beneficiaryName);
                        ps.setString(10, transferType);
                        ps.executeUpdate();
                    }
                    try (PreparedStatement ps = conn.prepareStatement(creditBalSql)) {
                        ps.setBigDecimal(1, amount);
                        ps.setInt(2, receiverAccountId);
                        ps.executeUpdate();
                    }
                }

                conn.commit();
                return "SUCCESS";

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // ── GET BY ACCOUNT ────────────────────────────────────────────────────

    public List<Transaction> getTransactionsByAccount(int accountId) throws SQLException {
        String sql = "SELECT t.*, a.account_number, a.holder_name " +
                     "FROM transactions t " +
                     "JOIN accounts a ON t.account_id = a.id " +
                     "WHERE t.account_id = ? " +
                     "ORDER BY t.created_at DESC";

        List<Transaction> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, accountId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── GET RECENT (all accounts) ─────────────────────────────────────────

    public List<Transaction> getRecentTransactions(int limit) throws SQLException {
        String sql = "SELECT t.*, a.account_number, a.holder_name " +
                     "FROM transactions t " +
                     "JOIN accounts a ON t.account_id = a.id " +
                     "ORDER BY t.created_at DESC LIMIT ?";

        List<Transaction> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    // ── DASHBOARD STATS ───────────────────────────────────────────────────

    public int getTotalTransactions() throws SQLException {
        String sql = "SELECT COUNT(*) FROM transactions";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    // ── HELPER ────────────────────────────────────────────────────────────

    private Transaction mapRow(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setId(rs.getInt("id"));
        t.setAccountId(rs.getInt("account_id"));
        t.setTxnType(rs.getString("txn_type"));
        t.setAmount(rs.getBigDecimal("amount"));
        t.setDescription(rs.getString("description"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        try { t.setPaymentMode(rs.getString("payment_mode")); }          catch (SQLException ignored) {}
        try { t.setReferenceNumber(rs.getString("reference_number")); }  catch (SQLException ignored) {}
        try { t.setAccountNumber(rs.getString("account_number")); }      catch (SQLException ignored) {}
        try { t.setHolderName(rs.getString("holder_name")); }            catch (SQLException ignored) {}
        try { t.setBeneficiaryAccount(rs.getString("beneficiary_account")); } catch (SQLException ignored) {}
        try { t.setBeneficiaryIfsc(rs.getString("beneficiary_ifsc")); }       catch (SQLException ignored) {}
        try { t.setBeneficiaryName(rs.getString("beneficiary_name")); }       catch (SQLException ignored) {}
        try { t.setTransferType(rs.getString("transfer_type")); }             catch (SQLException ignored) {}
        return t;
    }

    // ── Reference Number Generator ────────────────────────────────────────
    private String generateRef() {
        long ts = System.currentTimeMillis();
        String rand = Long.toHexString(Double.doubleToLongBits(Math.random())).substring(0, 4).toUpperCase();
        return "TXN-" + ts + "-" + rand;
    }
}
