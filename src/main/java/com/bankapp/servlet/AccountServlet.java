package com.bankapp.servlet;

import com.bankapp.dao.AccountDAO;
import com.bankapp.model.Account;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * AccountServlet — handles all CRUD operations for bank accounts.
 *
 *  GET  /accounts              → list all (or search if ?q= present)
 *  GET  /accounts?action=new   → show create form
 *  GET  /accounts?action=edit&id=X  → show edit form
 *  GET  /accounts?action=delete&id=X → show delete confirmation
 *  POST /accounts              → create new account
 *  POST /accounts?action=update → update existing account
 *  POST /accounts?action=delete → delete account
 */
public class AccountServlet extends HttpServlet {

    private final AccountDAO accountDAO = new AccountDAO();

    // ── GET ────────────────────────────────────────────────────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        String action = req.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {

                case "new":
                    req.getRequestDispatcher("/account-form.jsp").forward(req, resp);
                    break;

                case "edit":
                    int editId = Integer.parseInt(req.getParameter("id"));
                    Account editAcc = accountDAO.getAccountById(editId);
                    req.setAttribute("account", editAcc);
                    req.setAttribute("editMode", true);
                    req.getRequestDispatcher("/account-form.jsp").forward(req, resp);
                    break;

                case "delete":
                    int delId = Integer.parseInt(req.getParameter("id"));
                    Account delAcc = accountDAO.getAccountById(delId);
                    req.setAttribute("account", delAcc);
                    req.getRequestDispatcher("/delete-confirm.jsp").forward(req, resp);
                    break;

                default: // list
                    String query = req.getParameter("q");
                    List<Account> accounts;
                    if (query != null && !query.trim().isEmpty()) {
                        accounts = accountDAO.searchAccounts(query.trim());
                        req.setAttribute("searchQuery", query);
                    } else {
                        accounts = accountDAO.getAllAccounts();
                    }
                    req.setAttribute("accounts", accounts);
                    req.getRequestDispatcher("/accounts.jsp").forward(req, resp);
                    break;
            }

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/accounts.jsp").forward(req, resp);
        }
    }

    // ── POST ───────────────────────────────────────────────────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        String action = req.getParameter("action");
        if (action == null) action = "create";

        try {
            switch (action) {

                case "update":
                    Account updated = buildFromRequest(req);
                    updated.setId(Integer.parseInt(req.getParameter("id")));
                    accountDAO.updateAccount(updated);
                    resp.sendRedirect(req.getContextPath() + "/accounts?msg=updated");
                    break;

                case "delete":
                    int delId = Integer.parseInt(req.getParameter("id"));
                    accountDAO.deleteAccount(delId);
                    resp.sendRedirect(req.getContextPath() + "/accounts?msg=deleted");
                    break;

                default: // create
                    Account newAcc = buildFromRequest(req);
                    // Check duplicate account number
                    if (accountDAO.getAccountByNumber(newAcc.getAccountNumber()) != null) {
                        req.setAttribute("errorMsg", "Account number already exists.");
                        req.setAttribute("account", newAcc);
                        req.getRequestDispatcher("/account-form.jsp").forward(req, resp);
                        return;
                    }
                    accountDAO.createAccount(newAcc);
                    resp.sendRedirect(req.getContextPath() + "/accounts?msg=created");
                    break;
            }

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/account-form.jsp").forward(req, resp);
        }
    }

    // ── HELPERS ────────────────────────────────────────────────────────────

    private Account buildFromRequest(HttpServletRequest req) {
        Account a = new Account();
        a.setAccountNumber(req.getParameter("accountNumber"));
        a.setHolderName(req.getParameter("holderName"));
        a.setEmail(req.getParameter("email"));
        a.setPhone(req.getParameter("phone"));
        String balanceStr = req.getParameter("balance");
        a.setBalance(balanceStr != null && !balanceStr.isEmpty()
                ? new BigDecimal(balanceStr) : BigDecimal.ZERO);
        a.setAccountType(req.getParameter("accountType"));
        return a;
    }

    private boolean isLoggedIn(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null && session.getAttribute("loggedIn") != null;
    }
}
