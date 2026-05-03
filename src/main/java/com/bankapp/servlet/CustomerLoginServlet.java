package com.bankapp.servlet;

import com.bankapp.dao.UserDAO;
import com.bankapp.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * CustomerLoginServlet — GET shows login page, POST authenticates customer.
 * URL: /customer/login
 */
public class CustomerLoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Already logged in?
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("customerId") != null) {
            resp.sendRedirect(req.getContextPath() + "/customer/dashboard");
            return;
        }
        req.getRequestDispatcher("/customer-login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email    = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            User user = userDAO.login(email, password);
            if (user != null) {
                HttpSession session = req.getSession(true);
                session.setAttribute("customerId",   user.getId());
                session.setAttribute("customerName", user.getFullName());
                session.setAttribute("customerEmail", user.getEmail());
                resp.sendRedirect(req.getContextPath() + "/customer/dashboard");
            } else {
                req.setAttribute("errorMsg", "Invalid email or password.");
                req.getRequestDispatcher("/customer-login.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/customer-login.jsp").forward(req, resp);
        }
    }
}
