<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | Hospital Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="login-page">
    <div class="login-card">
        <div class="login-logo">
            <span class="logo-icon">🏥</span>
            <h1>HMS Portal</h1>
            <p>Hospital Management System</p>
        </div>

        <%-- Show error if login failed --%>
        <% String error = (String) request.getAttribute("error");
           if (error != null) { %>
            <div class="hms-alert hms-alert-danger">⚠️ <%= error %></div>
        <% } %>

        <form action="LoginServlet" method="post" class="hms-form">
            <div class="mb-3">
                <label class="form-label">Username</label>
                <input type="text" name="username" class="form-control"
                       placeholder="Enter username" required autofocus>
            </div>
            <div class="mb-4">
                <label class="form-label">Password</label>
                <input type="password" name="password" class="form-control"
                       placeholder="Enter password" required>
            </div>
            <button type="submit" class="btn-primary-hms w-100">🔐 Login</button>
        </form>

        <p class="text-center mt-3" style="font-size:.8rem;color:var(--muted);">
            Default: <strong>admin</strong> / <strong>admin123</strong>
        </p>
    </div>
</div>
</body>
</html>
