package com.bankapp.servlet;

import com.bankapp.dao.AccountDAO;
import com.bankapp.dao.TransactionDAO;
import com.bankapp.model.Account;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * TransferServlet — Admin-side fund transfer.
 *
 *  GET  /transfer?accountId=X  → show transfer form for account X
 *  POST /transfer               → verify admin password, execute transfer
 */
public class TransferServlet extends HttpServlet {

    private static final String ADMIN_USER = "admin";
    private static final String ADMIN_PASS = "admin123";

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
                req.setAttribute("account", account);
            }
            List<Account> allAccounts = accountDAO.getAllAccounts();
            req.setAttribute("allAccounts", allAccounts);
            req.getRequestDispatcher("/transfer.jsp").forward(req, resp);

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/transfer.jsp").forward(req, resp);
        }
    }

    // ── POST ───────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        String adminPassword    = req.getParameter("adminPassword");
        String fromAccountIdStr = req.getParameter("fromAccountId");
        String toAccountNumber  = req.getParameter("toAccountNumber");
        String ifscCode         = req.getParameter("ifscCode");
        String beneficiaryName  = req.getParameter("beneficiaryName");
        String amountStr        = req.getParameter("amount");
        String paymentMode      = req.getParameter("paymentMode");

        try {
            // ── 1. Verify admin password ──────────────────────────────────
            HttpSession session = req.getSession(false);
            String loggedUser = (String) session.getAttribute("username");
            if (!ADMIN_USER.equals(loggedUser) || !ADMIN_PASS.equals(adminPassword)) {
                req.setAttribute("errorMsg", "⛔ Incorrect admin password. Transfer rejected.");
                doGet(req, resp);
                return;
            }

            // ── 2. Validate inputs ────────────────────────────────────────
            if (fromAccountIdStr == null || fromAccountIdStr.isEmpty()) {
                req.setAttribute("errorMsg", "Please select a source account.");
                doGet(req, resp); return;
            }
            int fromAccountId = Integer.parseInt(fromAccountIdStr);
            BigDecimal amount = new BigDecimal(amountStr);
            if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                req.setAttribute("errorMsg", "Amount must be greater than zero.");
                doGet(req, resp); return;
            }
            if (toAccountNumber == null || toAccountNumber.trim().isEmpty()) {
                req.setAttribute("errorMsg", "Beneficiary account number is required.");
                doGet(req, resp); return;
            }
            if (ifscCode == null || ifscCode.trim().isEmpty()) {
                req.setAttribute("errorMsg", "IFSC code is required.");
                doGet(req, resp); return;
            }
            if (beneficiaryName == null || beneficiaryName.trim().isEmpty()) {
                req.setAttribute("errorMsg", "Beneficiary full name is required.");
                doGet(req, resp); return;
            }

            // ── 3. Execute transfer ───────────────────────────────────────
            String result = transactionDAO.transferFunds(
                    fromAccountId, toAccountNumber.trim(), ifscCode.trim().toUpperCase(),
                    beneficiaryName.trim(), amount, paymentMode);

            if ("SUCCESS".equals(result)) {
                resp.sendRedirect(req.getContextPath() + "/transfer?accountId=" + fromAccountId + "&msg=success");
            } else if ("INSUFFICIENT_FUNDS".equals(result)) {
                req.setAttribute("errorMsg", "Insufficient balance in the source account.");
                req.setAttribute("fromAccountId", fromAccountId);
                doGet(req, resp);
            } else {
                req.setAttribute("errorMsg", "Source account not found.");
                doGet(req, resp);
            }

        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "Invalid amount format.");
            doGet(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Transfer failed: " + e.getMessage());
            doGet(req, resp);
        }
    }

    // ── HELPERS ────────────────────────────────────────────────────────────

    private boolean isLoggedIn(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && session.getAttribute("loggedIn") != null;
    }
}
