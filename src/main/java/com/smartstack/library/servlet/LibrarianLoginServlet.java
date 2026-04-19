package com.smartstack.library.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * LibrarianLoginServlet — Handles librarian authentication and session management.
 *
 * <p>Routes:
 * <ul>
 *   <li>GET  /login  → displays the login form (login.jsp)</li>
 *   <li>POST /login  → validates credentials, creates session, redirects to dashboard</li>
 *   <li>GET  /logout → invalidates session, redirects to login</li>
 * </ul>
 *
 * <p>Note: For demonstration purposes, credentials are hardcoded.
 * In production, store hashed passwords in the librarians table and
 * use a secure comparison (e.g., BCrypt).
 */
@WebServlet(name = "LibrarianLoginServlet", urlPatterns = {"/login", "/logout"})
public class LibrarianLoginServlet extends HttpServlet {

    // Session attribute key — used across servlets/JSPs
    public static final String SESSION_LIBRARIAN = "loggedInLibrarian";

    // Demo credentials (replace with DB lookup + bcrypt in production)
    private static final String DEMO_USERNAME = "admin";
    private static final String DEMO_PASSWORD = "admin123";
    private static final String DEMO_FULL_NAME = "System Administrator";

    // ----------------------------------------------------------------
    // GET
    // ----------------------------------------------------------------

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getServletPath();

        // Handle logout
        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login?msg=loggedOut");
            return;
        }

        // If already logged in, redirect to dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute(SESSION_LIBRARIAN) != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        // Show login page
        req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
    }

    // ----------------------------------------------------------------
    // POST
    // ----------------------------------------------------------------

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Basic null/blank check
        if (username == null || username.isBlank() ||
            password == null || password.isBlank()) {
            req.setAttribute("errorMsg", "Username and password are required.");
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
            return;
        }

        username = username.trim();
        password = password.trim();

        // Validate credentials (swap with DB lookup + bcrypt in production)
        if (DEMO_USERNAME.equals(username) && DEMO_PASSWORD.equals(password)) {

            // Create a new session and store the librarian name
            HttpSession session = req.getSession(true);
            session.setAttribute(SESSION_LIBRARIAN, DEMO_FULL_NAME);
            session.setMaxInactiveInterval(30 * 60); // 30 minutes

            resp.sendRedirect(req.getContextPath() + "/dashboard");

        } else {
            req.setAttribute("errorMsg", "Invalid username or password. Please try again.");
            req.setAttribute("enteredUsername", username); // Preserve username in form
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
        }
    }
}
