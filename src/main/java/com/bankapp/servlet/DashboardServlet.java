package com.bankapp.servlet;

import com.bankapp.dao.AccountDAO;
import com.bankapp.dao.TransactionDAO;
import com.bankapp.model.Transaction;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * DashboardServlet — shows summary stats and recent transactions.
 * Requires an active session; redirects to login if not authenticated.
 */
public class DashboardServlet extends HttpServlet {

    private final AccountDAO     accountDAO     = new AccountDAO();
    private final TransactionDAO transactionDAO = new TransactionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Auth guard
        if (!isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            int          totalAccounts     = accountDAO.getTotalAccounts();
            BigDecimal   totalBalance      = accountDAO.getTotalBalance();
            int          totalTransactions = transactionDAO.getTotalTransactions();
            List<Transaction> recent       = transactionDAO.getRecentTransactions(10);

            req.setAttribute("totalAccounts",     totalAccounts);
            req.setAttribute("totalBalance",      totalBalance);
            req.setAttribute("totalTransactions", totalTransactions);
            req.setAttribute("recentTransactions", recent);

            req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);
        }
    }

    private boolean isLoggedIn(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && session.getAttribute("loggedIn") != null;
    }
}
