<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    // If already logged in, redirect to dashboard
    HttpSession existingSession = request.getSession(false);
    if (existingSession != null && existingSession.getAttribute("loggedInLibrarian") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    String errorMsg = (String) request.getAttribute("errorMsg");
    String enteredUsername = (String) request.getAttribute("enteredUsername");
    String msgParam = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <meta name="description" content="SmartStack Library — Librarian Login Portal"/>
    <title>Login — SmartStack Library</title>

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        /* ============================================================
           Reset & Base
           ============================================================ */
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --primary:        hsl(221, 90%, 56%);
            --primary-dark:   hsl(221, 90%, 44%);
            --primary-light:  hsl(221, 90%, 68%);
            --accent:         hsl(262, 80%, 58%);
            --bg-dark:        hsl(222, 28%, 8%);
            --bg-card:        hsl(222, 20%, 12%);
            --bg-input:       hsl(222, 20%, 16%);
            --border:         hsl(222, 20%, 22%);
            --text-primary:   hsl(220, 20%, 96%);
            --text-secondary: hsl(220, 12%, 64%);
            --success:        hsl(145, 63%, 49%);
            --danger:         hsl(0, 72%, 58%);
            --radius:         14px;
            --shadow-glow:    0 0 40px hsl(221 90% 56% / 0.2);
        }

        html, body {
            height: 100%;
            font-family: 'Inter', system-ui, sans-serif;
            background-color: var(--bg-dark);
            color: var(--text-primary);
        }

        /* ============================================================
           Animated Background
           ============================================================ */
        body {
            background-image:
                radial-gradient(ellipse at 20% 20%, hsl(221 90% 56% / 0.12) 0%, transparent 50%),
                radial-gradient(ellipse at 80% 80%, hsl(262 80% 58% / 0.10) 0%, transparent 50%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* Floating orbs */
        body::before, body::after {
            content: '';
            position: fixed;
            border-radius: 50%;
            filter: blur(80px);
            pointer-events: none;
            z-index: 0;
            animation: float 8s ease-in-out infinite;
        }
        body::before {
            width: 400px; height: 400px;
            top: -100px; left: -100px;
            background: hsl(221 90% 56% / 0.08);
            animation-delay: 0s;
        }
        body::after {
            width: 350px; height: 350px;
            bottom: -100px; right: -100px;
            background: hsl(262 80% 58% / 0.08);
            animation-delay: -4s;
        }
        @keyframes float {
            0%, 100% { transform: translateY(0) scale(1); }
            50%       { transform: translateY(-30px) scale(1.05); }
        }

        /* ============================================================
           Login Container
           ============================================================ */
        .login-wrapper {
            position: relative;
            z-index: 1;
            width: 100%;
            max-width: 440px;
            padding: 24px;
        }

        /* Brand header */
        .brand {
            text-align: center;
            margin-bottom: 32px;
        }
        .brand-logo {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 64px; height: 64px;
            border-radius: 18px;
            background: linear-gradient(135deg, var(--primary), var(--accent));
            font-size: 28px;
            margin-bottom: 16px;
            box-shadow: var(--shadow-glow);
            animation: pulse-logo 3s ease-in-out infinite;
        }
        @keyframes pulse-logo {
            0%, 100% { box-shadow: 0 0 20px hsl(221 90% 56% / 0.3); }
            50%       { box-shadow: 0 0 40px hsl(221 90% 56% / 0.6); }
        }
        .brand h1 {
            font-size: 1.75rem;
            font-weight: 800;
            background: linear-gradient(135deg, var(--text-primary), var(--primary-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .brand p {
            color: var(--text-secondary);
            font-size: 0.875rem;
            margin-top: 6px;
        }

        /* Card */
        .card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 36px 32px;
            backdrop-filter: blur(20px);
            box-shadow: 0 24px 48px hsl(0 0% 0% / 0.3);
            animation: slide-up 0.5s ease;
        }
        @keyframes slide-up {
            from { opacity: 0; transform: translateY(24px); }
            to   { opacity: 1; transform: translateY(0);    }
        }

        .card-title {
            font-size: 1.25rem;
            font-weight: 700;
            margin-bottom: 24px;
            color: var(--text-primary);
        }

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
            animation: slide-up 0.3s ease;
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
           Form Elements
           ============================================================ */
        .form-group {
            margin-bottom: 20px;
        }
        label {
            display: block;
            font-size: 0.813rem;
            font-weight: 600;
            color: var(--text-secondary);
            margin-bottom: 8px;
            letter-spacing: 0.03em;
            text-transform: uppercase;
        }
        .input-wrap {
            position: relative;
        }
        .input-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-secondary);
            font-size: 16px;
            pointer-events: none;
        }
        input[type="text"],
        input[type="password"] {
            width: 100%;
            padding: 12px 14px 12px 42px;
            background: var(--bg-input);
            border: 1.5px solid var(--border);
            border-radius: 10px;
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
            font-size: 0.9375rem;
            transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
            outline: none;
        }
        input[type="text"]:focus,
        input[type="password"]:focus {
            border-color: var(--primary);
            background: hsl(222, 24%, 18%);
            box-shadow: 0 0 0 3px hsl(221 90% 56% / 0.18);
        }
        input[type="text"]::placeholder,
        input[type="password"]::placeholder {
            color: hsl(220, 12%, 40%);
        }

        /* Submit button */
        .btn-login {
            width: 100%;
            padding: 13px;
            background: linear-gradient(135deg, var(--primary), var(--accent));
            color: #fff;
            border: none;
            border-radius: 10px;
            font-family: 'Inter', sans-serif;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            letter-spacing: 0.02em;
            transition: opacity 0.2s, transform 0.15s, box-shadow 0.2s;
            box-shadow: 0 4px 20px hsl(221 90% 56% / 0.35);
            margin-top: 4px;
        }
        .btn-login:hover {
            opacity: 0.92;
            transform: translateY(-1px);
            box-shadow: 0 8px 28px hsl(221 90% 56% / 0.45);
        }
        .btn-login:active {
            transform: translateY(0);
        }

        /* Demo credentials hint */
        .hint {
            margin-top: 20px;
            padding: 12px 14px;
            background: hsl(221 90% 56% / 0.07);
            border: 1px dashed hsl(221 90% 56% / 0.3);
            border-radius: 10px;
            font-size: 0.8125rem;
            color: var(--text-secondary);
            text-align: center;
        }
        .hint strong { color: var(--primary-light); }

        /* Footer */
        .footer {
            text-align: center;
            margin-top: 28px;
            font-size: 0.78rem;
            color: var(--text-secondary);
        }
    </style>
</head>
<body>

<div class="login-wrapper">

    <!-- Brand -->
    <div class="brand">
        <div class="brand-logo">📚</div>
        <h1>SmartStack Library</h1>
        <p>Librarian Portal &mdash; Jakarta EE 10 &amp; Tomcat 10</p>
    </div>

    <!-- Card -->
    <div class="card">
        <h2 class="card-title">Welcome back</h2>

        <!-- Alerts -->
        <% if (errorMsg != null) { %>
        <div class="alert alert-error" role="alert">
            <span>⚠</span> <%= errorMsg %>
        </div>
        <% } %>
        <% if ("loggedOut".equals(msgParam)) { %>
        <div class="alert alert-success" role="alert">
            <span>✓</span> You have been logged out successfully.
        </div>
        <% } %>

        <!-- Login Form -->
        <form id="loginForm" action="<%= request.getContextPath() %>/login" method="post" novalidate>

            <div class="form-group">
                <label for="username">Username</label>
                <div class="input-wrap">
                    <span class="input-icon">👤</span>
                    <input type="text"
                           id="username"
                           name="username"
                           placeholder="Enter your username"
                           value="<%= enteredUsername != null ? enteredUsername : "" %>"
                           autocomplete="username"
                           required/>
                </div>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <div class="input-wrap">
                    <span class="input-icon">🔒</span>
                    <input type="password"
                           id="password"
                           name="password"
                           placeholder="Enter your password"
                           autocomplete="current-password"
                           required/>
                </div>
            </div>

            <button type="submit" id="loginBtn" class="btn-login">
                Sign In &rarr;
            </button>
        </form>

        <!-- Demo credentials hint -->
        <div class="hint">
            Demo credentials &mdash; Username: <strong>admin</strong> &nbsp;|&nbsp; Password: <strong>admin123</strong>
        </div>
    </div>

    <div class="footer">
        &copy; 2024 SmartStack Library &mdash; Built with Jakarta EE 10 &amp; Hibernate 6
    </div>
</div>

<script>
    // Add loading state to button on submit
    document.getElementById('loginForm').addEventListener('submit', function () {
        const btn = document.getElementById('loginBtn');
        btn.textContent = 'Signing in…';
        btn.disabled = true;
    });
</script>
</body>
</html>
