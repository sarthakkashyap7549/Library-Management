<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>500 — Server Error | SmartStack Library</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Inter', sans-serif;
            background: hsl(222, 28%, 8%);
            color: hsl(220, 20%, 96%);
            min-height: 100vh;
            display: flex; align-items: center; justify-content: center;
            text-align: center; padding: 24px;
        }
        .code { font-size: 6rem; font-weight: 800; color: hsl(0, 72%, 58%); line-height: 1; }
        h1 { font-size: 1.5rem; margin: 16px 0 8px; }
        p  { color: hsl(220, 12%, 60%); margin-bottom: 24px; }
        a  {
            display: inline-block; padding: 10px 22px;
            background: linear-gradient(135deg, hsl(221,90%,56%), hsl(262,80%,58%));
            color: #fff; border-radius: 10px; text-decoration: none;
            font-weight: 600; font-size: 0.9rem;
        }
        a:hover { opacity: 0.88; }
    </style>
</head>
<body>
    <div>
        <div class="code">500</div>
        <h1>Internal Server Error</h1>
        <p>Something went wrong on our end. Please try again or contact the administrator.</p>
        <a href="<%= request.getContextPath() %>/dashboard">Go to Dashboard</a>
    </div>
</body>
</html>
