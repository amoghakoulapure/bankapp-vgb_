package com.bankapp.servlet;

import com.bankapp.dao.AccountDAO;
import com.bankapp.dao.TransactionDAO;
import com.bankapp.model.Account;
import com.bankapp.model.Transaction;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * TransactionServlet — handles credit/debit operations and viewing history.
 *
 *  GET  /transactions?accountId=X → view transaction history for account X
 *  POST /transactions              → add credit or debit transaction
 */
public class TransactionServlet extends HttpServlet {

    private final AccountDAO     accountDAO     = new AccountDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();

    // ── GET ────────────────────────────────────────────────────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        try {
            String accountIdStr = req.getParameter("accountId");
            if (accountIdStr != null && !accountIdStr.isEmpty()) {
                int accountId = Integer.parseInt(accountIdStr);
                Account account = accountDAO.getAccountById(accountId);
                List<Transaction> txns = transactionDAO.getTransactionsByAccount(accountId);
                req.setAttribute("account",      account);
                req.setAttribute("transactions", txns);
            }
            req.getRequestDispatcher("/transactions.jsp").forward(req, resp);

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/transactions.jsp").forward(req, resp);
        }
    }

    // ── POST ───────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        int accountId = Integer.parseInt(req.getParameter("accountId"));

        try {
            String txnType     = req.getParameter("txnType");
            BigDecimal amount  = new BigDecimal(req.getParameter("amount"));
            String description = req.getParameter("description");
            String paymentMode = req.getParameter("paymentMode");
            if (paymentMode == null || paymentMode.isEmpty()) paymentMode = "cash";

            if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                req.setAttribute("errorMsg", "Amount must be greater than zero.");
                doGet(req, resp);
                return;
            }

            Transaction txn = new Transaction(accountId, txnType, amount, description, paymentMode);
            boolean success = transactionDAO.addTransaction(txn);

            if (success) {
                resp.sendRedirect(req.getContextPath() + "/transactions?accountId=" + accountId + "&msg=success");
            } else {
                req.setAttribute("errorMsg", "Insufficient balance for this debit.");
                doGet(req, resp);
            }

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.setAttribute("accountId", accountId);
            doGet(req, resp);
        }
    }

    // ── HELPERS ────────────────────────────────────────────────────────────

    private boolean isLoggedIn(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && session.getAttribute("loggedIn") != null;
    }
}
