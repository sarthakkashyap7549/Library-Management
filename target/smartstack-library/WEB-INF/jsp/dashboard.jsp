<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"  %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    // Double-check auth (servlet also guards, but belt-and-suspenders)
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("loggedInLibrarian") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String librarianName = (String) sess.getAttribute("loggedInLibrarian");
    String errorMsg   = (String) request.getAttribute("errorMsg");
    String successMsg = (String) request.getAttribute("successMsg");
    String searchKw   = (String) request.getAttribute("searchKeyword");
    Long   totalBooks = (Long)   request.getAttribute("totalBooks");
    Long   availBooks = (Long)   request.getAttribute("availableBooks");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <meta name="description" content="SmartStack Library — Management Dashboard"/>
    <title>Dashboard — SmartStack Library</title>

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        /* ============================================================
           Reset & Tokens
           ============================================================ */
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --primary:        hsl(221, 90%, 56%);
            --primary-dark:   hsl(221, 90%, 44%);
            --primary-light:  hsl(221, 90%, 70%);
            --accent:         hsl(262, 80%, 58%);
            --success:        hsl(145, 63%, 49%);
            --danger:         hsl(0, 72%, 58%);
            --warning:        hsl(38, 92%, 55%);
            --bg-dark:        hsl(222, 28%, 8%);
            --bg-card:        hsl(222, 20%, 12%);
            --bg-input:       hsl(222, 20%, 16%);
            --bg-table-row:   hsl(222, 18%, 14%);
            --bg-row-alt:     hsl(222, 18%, 11%);
            --border:         hsl(222, 20%, 22%);
            --text-primary:   hsl(220, 20%, 96%);
            --text-secondary: hsl(220, 12%, 60%);
            --radius:         12px;
            --shadow:         0 4px 24px hsl(0 0% 0% / 0.3);
        }

        html { scroll-behavior: smooth; }
        body {
            font-family: 'Inter', system-ui, sans-serif;
            background-color: var(--bg-dark);
            color: var(--text-primary);
            min-height: 100vh;
            background-image:
                radial-gradient(ellipse at 10% 0%,   hsl(221 90% 56% / 0.07) 0%, transparent 45%),
                radial-gradient(ellipse at 90% 100%, hsl(262 80% 58% / 0.06) 0%, transparent 45%);
        }

        /* ============================================================
           Top Navigation Bar
           ============================================================ */
        .navbar {
            position: sticky;
            top: 0;
            z-index: 100;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 32px;
            height: 64px;
            background: hsl(222 28% 8% / 0.85);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border);
        }
        .nav-brand {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 1.1rem;
            font-weight: 800;
            text-decoration: none;
            color: var(--text-primary);
        }
        .nav-brand-icon {
            width: 34px; height: 34px;
            background: linear-gradient(135deg, var(--primary), var(--accent));
            border-radius: 9px;
            display: flex; align-items: center; justify-content: center;
            font-size: 16px;
        }
        .nav-right {
            display: flex;
            align-items: center;
            gap: 20px;
        }
        .nav-user {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.875rem;
            color: var(--text-secondary);
        }
        .nav-user-avatar {
            width: 32px; height: 32px;
            background: linear-gradient(135deg, var(--primary), var(--accent));
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 13px;
            font-weight: 700;
            color: #fff;
        }
        .btn-logout {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 7px 14px;
            background: transparent;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            color: var(--text-secondary);
            font-size: 0.8125rem;
            font-weight: 600;
            font-family: 'Inter', sans-serif;
            cursor: pointer;
            text-decoration: none;
            transition: border-color 0.2s, color 0.2s, background 0.2s;
        }
        .btn-logout:hover {
            border-color: var(--danger);
            color: hsl(0, 80%, 75%);
            background: hsl(0 72% 58% / 0.08);
        }

        /* ============================================================
           Main Content Layout
           ============================================================ */
        .main {
            max-width: 1200px;
            margin: 0 auto;
            padding: 32px 24px 60px;
        }

        .page-header {
            margin-bottom: 28px;
        }
        .page-header h1 {
            font-size: 1.75rem;
            font-weight: 800;
            margin-bottom: 4px;
        }
        .page-header p {
            color: var(--text-secondary);
            font-size: 0.9rem;
        }

        /* ============================================================
           Stats Cards
           ============================================================ */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 16px;
            margin-bottom: 28px;
        }
        .stat-card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 20px 22px;
            position: relative;
            overflow: hidden;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow);
        }
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0;
            width: 3px; height: 100%;
        }
        .stat-card.total::before   { background: var(--primary); }
        .stat-card.avail::before   { background: var(--success); }
        .stat-card.checked::before { background: var(--warning); }

        .stat-label {
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.06em;
            color: var(--text-secondary);
            margin-bottom: 8px;
        }
        .stat-value {
            font-size: 2rem;
            font-weight: 800;
            line-height: 1;
        }
        .stat-card.total .stat-value   { color: var(--primary-light); }
        .stat-card.avail .stat-value   { color: hsl(145, 70%, 65%); }
        .stat-card.checked .stat-value { color: hsl(38, 95%, 70%); }

        /* ============================================================
           Alerts
           ============================================================ */
        .alert {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 12px 16px;
            border-radius: 10px;
            font-size: 0.875rem;
            margin-bottom: 20px;
            animation: fade-in 0.3s ease;
        }
        @keyframes fade-in {
            from { opacity: 0; transform: translateY(-8px); }
            to   { opacity: 1; transform: translateY(0);    }
        }
        .alert-error {
            background: hsl(0 72% 58% / 0.12);
            border: 1px solid hsl(0 72% 58% / 0.35);
            color: hsl(0, 80%, 75%);
        }
        .alert-success {
            background: hsl(145 63% 49% / 0.12);
            border: 1px solid hsl(145 63% 49% / 0.35);
            color: hsl(145, 70%, 70%);
        }

        /* ============================================================
           Panel (shared card style)
           ============================================================ */
        .panel {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            overflow: hidden;
            margin-bottom: 24px;
        }
        .panel-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 16px 20px;
            border-bottom: 1px solid var(--border);
        }
        .panel-title {
            font-size: 1rem;
            font-weight: 700;
        }
        .panel-body { padding: 20px; }

        /* ============================================================
           Add Book Form
           ============================================================ */
        .add-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 14px;
            align-items: end;
        }
        .form-group { display: flex; flex-direction: column; gap: 6px; }
        .form-group label {
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: var(--text-secondary);
        }
        .form-control {
            padding: 10px 12px;
            background: var(--bg-input);
            border: 1.5px solid var(--border);
            border-radius: 9px;
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
            font-size: 0.9rem;
            transition: border-color 0.2s, box-shadow 0.2s;
            outline: none;
        }
        .form-control:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px hsl(221 90% 56% / 0.18);
        }
        .form-control::placeholder { color: hsl(220, 12%, 35%); }

        /* Checkbox toggle */
        .toggle-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .toggle-wrap {
            display: flex;
            align-items: center;
            gap: 10px;
            height: 41px;
        }
        .toggle-input { display: none; }
        .toggle-label {
            position: relative;
            width: 44px; height: 24px;
            background: var(--border);
            border-radius: 50px;
            cursor: pointer;
            transition: background 0.25s;
        }
        .toggle-label::after {
            content: '';
            position: absolute;
            top: 3px; left: 3px;
            width: 18px; height: 18px;
            background: #fff;
            border-radius: 50%;
            transition: transform 0.25s;
        }
        .toggle-input:checked + .toggle-label { background: var(--success); }
        .toggle-input:checked + .toggle-label::after { transform: translateX(20px); }
        .toggle-text { font-size: 0.875rem; color: var(--text-secondary); }

        /* Buttons */
        .btn {
            padding: 10px 18px;
            border: none;
            border-radius: 9px;
            font-family: 'Inter', sans-serif;
            font-size: 0.875rem;
            font-weight: 600;
            cursor: pointer;
            transition: opacity 0.2s, transform 0.15s, box-shadow 0.2s;
            white-space: nowrap;
        }
        .btn:hover  { opacity: 0.88; transform: translateY(-1px); }
        .btn:active { transform: translateY(0); }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--accent));
            color: #fff;
            box-shadow: 0 4px 14px hsl(221 90% 56% / 0.3);
        }
        .btn-danger {
            background: hsl(0 72% 58% / 0.15);
            color: hsl(0, 80%, 75%);
            border: 1.5px solid hsl(0 72% 58% / 0.35);
        }
        .btn-danger:hover { background: hsl(0 72% 58% / 0.25); }
        .btn-warning {
            background: hsl(38 92% 55% / 0.15);
            color: hsl(38, 95%, 72%);
            border: 1.5px solid hsl(38 92% 55% / 0.35);
        }
        .btn-warning:hover { background: hsl(38 92% 55% / 0.25); }
        .btn-sm { padding: 6px 12px; font-size: 0.8rem; }

        /* ============================================================
           Search Bar
           ============================================================ */
        .search-bar {
            display: flex;
            gap: 10px;
            align-items: center;
        }
        .search-input-wrap { position: relative; flex: 1; }
        .search-icon {
            position: absolute;
            left: 12px; top: 50%;
            transform: translateY(-50%);
            color: var(--text-secondary);
            font-size: 15px;
            pointer-events: none;
        }
        .search-input {
            width: 100%;
            padding: 9px 12px 9px 36px;
            background: var(--bg-input);
            border: 1.5px solid var(--border);
            border-radius: 9px;
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
            font-size: 0.9rem;
            transition: border-color 0.2s;
            outline: none;
        }
        .search-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px hsl(221 90% 56% / 0.18);
        }
        .search-input::placeholder { color: hsl(220, 12%, 35%); }

        /* ============================================================
           Books Table
           ============================================================ */
        .table-wrap { overflow-x: auto; }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.875rem;
        }
        thead th {
            padding: 12px 16px;
            text-align: left;
            font-size: 0.72rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.06em;
            color: var(--text-secondary);
            border-bottom: 1px solid var(--border);
            white-space: nowrap;
        }
        tbody tr {
            border-bottom: 1px solid hsl(222 20% 22% / 0.5);
            transition: background 0.15s;
        }
        tbody tr:nth-child(even) { background: var(--bg-row-alt); }
        tbody tr:hover { background: hsl(222 20% 18% / 0.8); }
        tbody td {
            padding: 13px 16px;
            vertical-align: middle;
        }
        .td-id { color: var(--text-secondary); font-weight: 500; }
        .td-isbn { font-family: 'Courier New', monospace; font-size: 0.8rem; color: var(--primary-light); }
        .td-title { font-weight: 600; max-width: 260px; }
        .td-author { color: var(--text-secondary); }

        /* Status badge */
        .badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 50px;
            font-size: 0.75rem;
            font-weight: 600;
            white-space: nowrap;
        }
        .badge-available {
            background: hsl(145 63% 49% / 0.15);
            color: hsl(145, 70%, 65%);
            border: 1px solid hsl(145 63% 49% / 0.3);
        }
        .badge-unavailable {
            background: hsl(0 72% 58% / 0.12);
            color: hsl(0, 80%, 70%);
            border: 1px solid hsl(0 72% 58% / 0.25);
        }
        .dot {
            width: 6px; height: 6px;
            border-radius: 50%;
            display: inline-block;
        }
        .dot-green { background: hsl(145, 70%, 55%); }
        .dot-red   { background: hsl(0, 72%, 58%); }

        /* Actions column */
        .td-actions {
            display: flex;
            gap: 6px;
            align-items: center;
        }

        /* Empty state */
        .empty-state {
            text-align: center;
            padding: 48px 16px;
            color: var(--text-secondary);
        }
        .empty-icon { font-size: 3rem; margin-bottom: 12px; }
        .empty-state p { font-size: 0.9rem; }

        /* ============================================================
           Responsive
           ============================================================ */
        @media (max-width: 768px) {
            .navbar { padding: 0 16px; }
            .main   { padding: 20px 16px 48px; }
            .add-form { grid-template-columns: 1fr; }
            .panel-header { flex-direction: column; align-items: flex-start; gap: 10px; }
        }
    </style>
</head>
<body>

<!-- ============================================================
     Navigation Bar
     ============================================================ -->
<nav class="navbar">
    <a class="nav-brand" href="<%= request.getContextPath() %>/dashboard">
        <div class="nav-brand-icon">📚</div>
        SmartStack Library
    </a>
    <div class="nav-right">
        <div class="nav-user">
            <div class="nav-user-avatar"><%= librarianName.substring(0,1).toUpperCase() %></div>
            <span><%= librarianName %></span>
        </div>
        <a href="<%= request.getContextPath() %>/logout" class="btn-logout" id="logoutBtn">
            ⎋ Logout
        </a>
    </div>
</nav>

<!-- ============================================================
     Main Content
     ============================================================ -->
<main class="main">

    <!-- Page Header -->
    <div class="page-header">
        <h1>Library Dashboard</h1>
        <p>Manage your library catalog &mdash; add, search, and track books.</p>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card total">
            <div class="stat-label">Total Books</div>
            <div class="stat-value"><%= totalBooks != null ? totalBooks : 0 %></div>
        </div>
        <div class="stat-card avail">
            <div class="stat-label">Available</div>
            <div class="stat-value"><%= availBooks != null ? availBooks : 0 %></div>
        </div>
        <div class="stat-card checked">
            <div class="stat-label">Checked Out</div>
            <div class="stat-value">
                <%= (totalBooks != null && availBooks != null) ? (totalBooks - availBooks) : 0 %>
            </div>
        </div>
    </div>

    <!-- Alerts -->
    <% if (errorMsg != null) { %>
    <div class="alert alert-error" role="alert">⚠ <%= errorMsg %></div>
    <% } %>
    <% if (successMsg != null) { %>
    <div class="alert alert-success" role="alert">✓ <%= successMsg %></div>
    <% } %>

    <!-- Add Book Panel -->
    <div class="panel">
        <div class="panel-header">
            <span class="panel-title">➕ Add New Book</span>
        </div>
        <div class="panel-body">
            <form id="addBookForm" action="<%= request.getContextPath() %>/dashboard?action=add" method="post">
                <div class="add-form">

                    <div class="form-group">
                        <label for="isbn">ISBN</label>
                        <input type="text" id="isbn" name="isbn" class="form-control"
                               placeholder="e.g. 978-0-13-468599-1" required/>
                    </div>

                    <div class="form-group">
                        <label for="title">Title</label>
                        <input type="text" id="title" name="title" class="form-control"
                               placeholder="Book title" required/>
                    </div>

                    <div class="form-group">
                        <label for="author">Author</label>
                        <input type="text" id="author" name="author" class="form-control"
                               placeholder="Author name" required/>
                    </div>

                    <div class="toggle-group">
                        <label>Available?</label>
                        <div class="toggle-wrap">
                            <input type="checkbox" id="isAvailable" name="isAvailable"
                                   class="toggle-input" checked/>
                            <label for="isAvailable" class="toggle-label"></label>
                            <span class="toggle-text">Yes</span>
                        </div>
                    </div>

                    <div class="form-group" style="justify-content: flex-end;">
                        <label>&nbsp;</label>
                        <button type="submit" id="addBookBtn" class="btn btn-primary">
                            + Add Book
                        </button>
                    </div>

                </div>
            </form>
        </div>
    </div>

    <!-- Books Table Panel -->
    <div class="panel">
        <div class="panel-header">
            <span class="panel-title">📖 Book Catalog</span>

            <!-- Search -->
            <form id="searchForm" action="<%= request.getContextPath() %>/dashboard" method="get"
                  class="search-bar">
                <div class="search-input-wrap">
                    <span class="search-icon">🔍</span>
                    <input type="text"
                           id="searchInput"
                           name="search"
                           class="search-input"
                           placeholder="Search by title or author…"
                           value="<%= searchKw != null ? searchKw : "" %>"/>
                </div>
                <button type="submit" class="btn btn-primary" style="padding: 9px 16px;">Search</button>
                <% if (searchKw != null && !searchKw.isEmpty()) { %>
                <a href="<%= request.getContextPath() %>/dashboard"
                   class="btn" style="padding: 9px 14px; border: 1.5px solid var(--border);
                   color: var(--text-secondary); background: transparent; text-decoration: none;">
                    ✕ Clear
                </a>
                <% } %>
            </form>
        </div>

        <div class="table-wrap">
            <c:choose>
                <c:when test="${empty books}">
                    <div class="empty-state">
                        <div class="empty-icon">📭</div>
                        <p>No books found<c:if test="${not empty searchKeyword}"> matching "<strong>${searchKeyword}</strong>"</c:if>.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <table>
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>ISBN</th>
                                <th>Title</th>
                                <th>Author</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="book" items="${books}">
                            <tr>
                                <td class="td-id">${book.id}</td>
                                <td class="td-isbn">${book.isbn}</td>
                                <td class="td-title">${book.title}</td>
                                <td class="td-author">${book.author}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${book.available}">
                                            <span class="badge badge-available">
                                                <span class="dot dot-green"></span> Available
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-unavailable">
                                                <span class="dot dot-red"></span> Checked Out
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="td-actions">
                                        <!-- Toggle availability -->
                                        <form action="${pageContext.request.contextPath}/dashboard?action=toggle"
                                              method="post" style="display:inline;">
                                            <input type="hidden" name="id" value="${book.id}"/>
                                            <input type="hidden" name="currentAvailable" value="${book.available}"/>
                                            <button type="submit"
                                                    class="btn btn-sm btn-warning"
                                                    title="${book.available ? 'Mark as Checked Out' : 'Mark as Available'}">
                                                ${book.available ? '⇃ Check Out' : '↑ Return'}
                                            </button>
                                        </form>
                                        <!-- Delete -->
                                        <form action="${pageContext.request.contextPath}/dashboard?action=delete"
                                              method="post" style="display:inline;"
                                              onsubmit="return confirm('Delete book: ${book.title}?');">
                                            <input type="hidden" name="id" value="${book.id}"/>
                                            <button type="submit" class="btn btn-sm btn-danger" title="Delete">
                                                🗑 Delete
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

</main>

<script>
    // Auto-dismiss alerts after 5 seconds
    document.querySelectorAll('.alert').forEach(function(el) {
        setTimeout(function() {
            el.style.transition = 'opacity 0.5s';
            el.style.opacity = '0';
            setTimeout(function() { el.remove(); }, 500);
        }, 5000);
    });

    // Toggle label text with checkbox state
    const toggleInput = document.getElementById('isAvailable');
    const toggleText  = document.querySelector('.toggle-text');
    if (toggleInput && toggleText) {
        toggleInput.addEventListener('change', function () {
            toggleText.textContent = this.checked ? 'Yes' : 'No';
        });
    }
</script>

</body>
</html>
