package com.bankapp.servlet;

import com.bankapp.dao.UserDAO;
import com.bankapp.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * CustomerRegisterServlet — GET shows register page, POST creates customer account.
 * URL: /customer/register
 */
public class CustomerRegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String fullName  = req.getParameter("fullName");
        String email     = req.getParameter("email");
        String phone     = req.getParameter("phone");
        String pan       = req.getParameter("pan");
        String password  = req.getParameter("password");
        String confirm   = req.getParameter("confirmPassword");

        // Basic validation
        if (!password.equals(confirm)) {
            req.setAttribute("errorMsg", "Passwords do not match.");
            req.setAttribute("fullName", fullName);
            req.setAttribute("email",    email);
            req.setAttribute("phone",    phone);
            req.setAttribute("pan",      pan);
            req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 6) {
            req.setAttribute("errorMsg", "Password must be at least 6 characters.");
            req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
            return;
        }

        try {
            // Check duplicate email
            if (userDAO.findByEmail(email) != null) {
                req.setAttribute("errorMsg", "An account with this email already exists.");
                req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
                return;
            }

            User user = new User(fullName, email, phone, pan, null);
            boolean ok = userDAO.registerUser(user, password);

            if (ok) {
                resp.sendRedirect(req.getContextPath() + "/customer/login?msg=registered");
            } else {
                req.setAttribute("errorMsg", "Registration failed. Please try again.");
                req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error: " + e.getMessage());
            req.getRequestDispatcher("/customer-register.jsp").forward(req, resp);
        }
    }
}
