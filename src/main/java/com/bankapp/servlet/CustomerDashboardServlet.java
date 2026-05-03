package com.bankapp.servlet;

import com.bankapp.dao.AccountApplicationDAO;
import com.bankapp.dao.AccountDAO;
import com.bankapp.dao.TransactionDAO;
import com.bankapp.model.Account;
import com.bankapp.model.AccountApplication;
import com.bankapp.model.Transaction;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * CustomerDashboardServlet — shows customer's accounts, balance, transactions,
 * and application statuses.
 * URL: /customer/dashboard
 */
public class CustomerDashboardServlet extends HttpServlet {

    private final AccountApplicationDAO appDAO     = new AccountApplicationDAO();
    private final AccountDAO            accountDAO = new AccountDAO();
    private final TransactionDAO        txnDAO     = new TransactionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isCustomerLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/customer/login");
            return;
        }

        HttpSession session   = req.getSession();
        int customerId        = (Integer) session.getAttribute("customerId");
        String customerEmail  = (String) session.getAttribute("customerEmail");

        try {
            // ── Applications ────────────────────────────────────────────
            List<AccountApplication> apps = appDAO.getByUserId(customerId);
            req.setAttribute("applications", apps);

            // ── Linked bank accounts (by email match) ───────────────────
            List<Account> myAccounts = accountDAO.getAccountsByEmail(customerEmail);
            req.setAttribute("myAccounts", myAccounts);

            // ── Transactions for all linked accounts ─────────────────────
            List<Transaction> allTxns = new ArrayList<>();
            for (Account a : myAccounts) {
                allTxns.addAll(txnDAO.getTransactionsByAccount(a.getId()));
            }
            // Sort descending by date
            allTxns.sort((t1, t2) -> {
                if (t1.getCreatedAt() == null) return 1;
                if (t2.getCreatedAt() == null) return -1;
                return t2.getCreatedAt().compareTo(t1.getCreatedAt());
            });
            req.setAttribute("transactions", allTxns);

            req.getRequestDispatcher("/customer-dashboard.jsp").forward(req, resp);

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/customer-dashboard.jsp").forward(req, resp);
        }
    }

    private boolean isCustomerLoggedIn(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && s.getAttribute("customerId") != null;
    }
}
