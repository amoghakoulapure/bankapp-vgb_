package com.bankapp.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * ContactServlet — serves the public contact/branch info page.
 * URL: /contact
 */
public class ContactServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/contact.jsp").forward(req, resp);
    }
}
