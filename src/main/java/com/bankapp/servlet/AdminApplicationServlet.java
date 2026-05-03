package com.bankapp.servlet;

import com.bankapp.dao.AccountApplicationDAO;
import com.bankapp.model.AccountApplication;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * AdminApplicationServlet — admin views all account applications,
 * approves (→ auto-creates account + 12-digit number) or rejects them.
 *
 *  GET  /admin/applications              → list all
 *  GET  /admin/applications?filter=pending → filter by status
 *  POST /admin/applications?action=approve&id=X → approve
 *  POST /admin/applications?action=reject&id=X  → reject
 */
public class AdminApplicationServlet extends HttpServlet {

    private final AccountApplicationDAO appDAO = new AccountApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdminLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            String filter = req.getParameter("filter");
            List<AccountApplication> apps;
            if (filter != null && (filter.equals("pending") || filter.equals("approved") || filter.equals("rejected"))) {
                apps = appDAO.getByStatus(filter);
                req.setAttribute("activeFilter", filter);
            } else {
                apps = appDAO.getAllApplications();
                req.setAttribute("activeFilter", "all");
            }
            req.setAttribute("applications", apps);
            req.setAttribute("pendingCount", appDAO.countPending());
            req.getRequestDispatcher("/admin-applications.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/admin-applications.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdminLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action    = req.getParameter("action");
        int    appId     = Integer.parseInt(req.getParameter("id"));
        String adminNote = req.getParameter("adminNote");

        try {
            if ("approve".equals(action)) {
                String accountNumber = appDAO.approveApplication(appId, adminNote);
                resp.sendRedirect(req.getContextPath() + "/admin/applications?msg=approved&acc=" + accountNumber);
            } else if ("reject".equals(action)) {
                appDAO.rejectApplication(appId, adminNote);
                resp.sendRedirect(req.getContextPath() + "/admin/applications?msg=rejected");
            } else {
                resp.sendRedirect(req.getContextPath() + "/admin/applications");
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            doGet(req, resp);
        }
    }

    private boolean isAdminLoggedIn(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && s.getAttribute("loggedIn") != null;
    }
}
