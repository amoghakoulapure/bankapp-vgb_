package com.bankapp.servlet;

import com.bankapp.dao.AccountDAO;
import com.bankapp.dao.TransactionDAO;
import com.bankapp.dao.UserDAO;
import com.bankapp.model.Account;
import com.bankapp.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * CustomerTransferServlet — Customer-side fund transfer.
 *
 *  GET  /customer/transfer  → show transfer form (source account auto-selected)
 *  POST /customer/transfer  → verify customer login password, execute transfer
 */
public class CustomerTransferServlet extends HttpServlet {

    private final AccountDAO     accountDAO     = new AccountDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();
    private final UserDAO        userDAO        = new UserDAO();

    // ── GET ────────────────────────────────────────────────────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isCustomerLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/customer/login"); return;
        }

        try {
            String customerEmail = (String) req.getSession(false).getAttribute("customerEmail");
            // Fetch all accounts whose holder email matches the customer (approved accounts)
            List<Account> myAccounts = accountDAO.getAccountsByEmail(customerEmail);
            req.setAttribute("myAccounts", myAccounts);
            req.getRequestDispatcher("/customer-transfer.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error loading accounts: " + e.getMessage());
            req.getRequestDispatcher("/customer-transfer.jsp").forward(req, resp);
        }
    }

    // ── POST ───────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isCustomerLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/customer/login"); return;
        }

        String loginPassword    = req.getParameter("loginPassword");
        String fromAccountIdStr = req.getParameter("fromAccountId");
        String toAccountNumber  = req.getParameter("toAccountNumber");
        String ifscCode         = req.getParameter("ifscCode");
        String beneficiaryName  = req.getParameter("beneficiaryName");
        String amountStr        = req.getParameter("amount");
        String paymentMode      = req.getParameter("paymentMode");

        try {
            HttpSession session    = req.getSession(false);
            String customerEmail   = (String) session.getAttribute("customerEmail");

            // ── 1. Re-authenticate customer password ──────────────────────
            User verifiedUser = userDAO.login(customerEmail, loginPassword);
            if (verifiedUser == null) {
                req.setAttribute("errorMsg", "⛔ Incorrect password. Transfer rejected for security.");
                doGet(req, resp);
                return;
            }

            // ── 2. Validate inputs ────────────────────────────────────────
            if (fromAccountIdStr == null || fromAccountIdStr.isEmpty()) {
                req.setAttribute("errorMsg", "Please select your source account.");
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

            // ── 3. Security: ensure fromAccountId belongs to this customer ─
            Account srcAccount = accountDAO.getAccountById(fromAccountId);
            if (srcAccount == null || !customerEmail.equalsIgnoreCase(srcAccount.getEmail())) {
                req.setAttribute("errorMsg", "You are not authorised to transfer from this account.");
                doGet(req, resp); return;
            }

            // ── 4. Execute transfer ───────────────────────────────────────
            String result = transactionDAO.transferFunds(
                    fromAccountId, toAccountNumber.trim(), ifscCode.trim().toUpperCase(),
                    beneficiaryName.trim(), amount, paymentMode);

            if ("SUCCESS".equals(result)) {
                resp.sendRedirect(req.getContextPath() + "/customer/transfer?msg=success");
            } else if ("INSUFFICIENT_FUNDS".equals(result)) {
                req.setAttribute("errorMsg", "Insufficient balance in your account.");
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

    private boolean isCustomerLoggedIn(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && session.getAttribute("customerId") != null;
    }
}
