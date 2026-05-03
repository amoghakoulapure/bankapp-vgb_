package com.bankapp.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * CustomerLogoutServlet — invalidates customer session.
 * URL: /customer/logout
 */
public class CustomerLogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.removeAttribute("customerId");
            session.removeAttribute("customerName");
            session.removeAttribute("customerEmail");
        }
        resp.sendRedirect(req.getContextPath() + "/customer/login?msg=loggedout");
    }
}
