package com.bankapp.servlet;

import com.bankapp.dao.AccountApplicationDAO;
import com.bankapp.model.AccountApplication;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * AccountApplicationServlet — customer submits a new account application.
 * URL: /customer/apply
 */
public class AccountApplicationServlet extends HttpServlet {

    private final AccountApplicationDAO appDAO = new AccountApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isCustomerLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/customer/login");
            return;
        }
        req.getRequestDispatcher("/apply-account.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isCustomerLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/customer/login");
            return;
        }

        int customerId = (Integer) req.getSession().getAttribute("customerId");

        try {
            AccountApplication app = new AccountApplication();
            app.setUserId(customerId);
            app.setFullName(req.getParameter("fullName"));
            app.setEmail(req.getParameter("email"));
            app.setPhone(req.getParameter("phone"));
            app.setPan(req.getParameter("pan"));
            app.setAddress(req.getParameter("address"));
            app.setAccountType(req.getParameter("accountType"));

            appDAO.submitApplication(app);
            resp.sendRedirect(req.getContextPath() + "/customer/dashboard?msg=applied");

        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error submitting application: " + e.getMessage());
            req.getRequestDispatcher("/apply-account.jsp").forward(req, resp);
        }
    }

    private boolean isCustomerLoggedIn(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && s.getAttribute("customerId") != null;
    }
}
