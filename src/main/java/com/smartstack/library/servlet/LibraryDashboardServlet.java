package com.smartstack.library.servlet;

import com.smartstack.library.dao.BookDAO;
import com.smartstack.library.model.Book;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/**
 * LibraryDashboardServlet — Main dashboard for the library management system.
 *
 * <p>Routes:
 * <ul>
 *   <li>GET  /dashboard           → lists all books (with optional search)</li>
 *   <li>POST /dashboard?action=add    → adds a new book</li>
 *   <li>POST /dashboard?action=delete → deletes a book by id</li>
 *   <li>POST /dashboard?action=toggle → toggles availability of a book</li>
 * </ul>
 *
 * <p>All routes are protected: unauthenticated requests are redirected to /login.
 * This is a plain POJO servlet — no EJB, CDI, or Spring are used.
 */
@WebServlet(name = "LibraryDashboardServlet", urlPatterns = {"/dashboard"})
public class LibraryDashboardServlet extends HttpServlet {

    // Manual dependency injection (no EJB / CDI)
    private final BookDAO bookDAO = new BookDAO();

    // ----------------------------------------------------------------
    // Auth Guard
    // ----------------------------------------------------------------

    /**
     * Checks whether the current request has a valid librarian session.
     *
     * @return {@code true} if authenticated; {@code false} otherwise
     */
    private boolean isAuthenticated(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session != null &&
               session.getAttribute(LibrarianLoginServlet.SESSION_LIBRARIAN) != null;
    }

    // ----------------------------------------------------------------
    // GET — List / Search Books
    // ----------------------------------------------------------------

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String keyword = req.getParameter("search");

        // Fetch books (full list or search results)
        List<Book> books;
        if (keyword != null && !keyword.isBlank()) {
            books = bookDAO.search(keyword.trim());
            req.setAttribute("searchKeyword", keyword.trim());
        } else {
            books = bookDAO.findAll();
        }

        // Stats for summary cards
        req.setAttribute("books",          books);
        req.setAttribute("totalBooks",     bookDAO.count());
        req.setAttribute("availableBooks", bookDAO.countAvailable());

        req.getRequestDispatcher("/WEB-INF/jsp/dashboard.jsp").forward(req, resp);
    }

    // ----------------------------------------------------------------
    // POST — Add / Delete / Toggle
    // ----------------------------------------------------------------

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");

        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        switch (action) {
            case "add"    -> handleAdd(req, resp);
            case "delete" -> handleDelete(req, resp);
            case "toggle" -> handleToggle(req, resp);
            default       -> resp.sendRedirect(req.getContextPath() + "/dashboard");
        }
    }

    // ----------------------------------------------------------------
    // Handler: Add Book
    // ----------------------------------------------------------------

    private void handleAdd(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String isbn   = trimParam(req, "isbn");
        String title  = trimParam(req, "title");
        String author = trimParam(req, "author");
        String availStr = req.getParameter("isAvailable");
        boolean available = "on".equals(availStr) || "true".equals(availStr);

        // Server-side validation
        if (isbn.isEmpty() || title.isEmpty() || author.isEmpty()) {
            req.setAttribute("errorMsg", "ISBN, Title, and Author are required fields.");
            doGet(req, resp); // re-render dashboard with error
            return;
        }

        // Check for duplicate ISBN
        if (bookDAO.findByIsbn(isbn).isPresent()) {
            req.setAttribute("errorMsg", "A book with ISBN '" + isbn + "' already exists.");
            doGet(req, resp);
            return;
        }

        try {
            Book book = new Book(isbn, title, author, available);
            bookDAO.save(book);
            req.setAttribute("successMsg", "Book \"" + title + "\" added successfully!");
        } catch (RuntimeException e) {
            req.setAttribute("errorMsg", "Failed to add book: " + e.getMessage());
        }

        doGet(req, resp);
    }

    // ----------------------------------------------------------------
    // Handler: Delete Book
    // ----------------------------------------------------------------

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String idStr = req.getParameter("id");
        if (idStr != null && !idStr.isBlank()) {
            try {
                bookDAO.deleteById(Long.parseLong(idStr));
            } catch (NumberFormatException e) {
                // Ignore malformed id
            } catch (RuntimeException e) {
                System.err.println("[Dashboard] Delete failed: " + e.getMessage());
            }
        }
        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }

    // ----------------------------------------------------------------
    // Handler: Toggle Availability
    // ----------------------------------------------------------------

    private void handleToggle(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String idStr        = req.getParameter("id");
        String availableStr = req.getParameter("currentAvailable");

        if (idStr != null && !idStr.isBlank()) {
            try {
                long id = Long.parseLong(idStr);
                // Flip the current value
                boolean currentAvailable = "true".equals(availableStr);
                bookDAO.updateAvailability(id, !currentAvailable);
            } catch (NumberFormatException e) {
                // Ignore malformed id
            } catch (RuntimeException e) {
                System.err.println("[Dashboard] Toggle failed: " + e.getMessage());
            }
        }
        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }

    // ----------------------------------------------------------------
    // Helpers
    // ----------------------------------------------------------------

    private String trimParam(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        return (val == null) ? "" : val.trim();
    }
}
