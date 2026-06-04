<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("admin") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Doctor | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header">
        <h2>➕ Add New Doctor</h2>
        <p>Fill in the form below to add a doctor to the system.</p>
    </div>

    <% if ("1".equals(request.getParameter("error"))) { %>
        <div class="hms-alert hms-alert-danger">⚠️ Failed to add doctor. Please try again.</div>
    <% } %>

    <div class="hms-card" style="max-width:500px;">
        <form action="${pageContext.request.contextPath}/AddDoctorServlet" method="post" class="hms-form">
            <div class="mb-3">
                <label class="form-label">Doctor Name</label>
                <input type="text" name="name" class="form-control"
                       placeholder="e.g. Dr. Anil Verma" required>
            </div>
            <div class="mb-4">
                <label class="form-label">Specialization</label>
                <input type="text" name="specialization" class="form-control"
                       placeholder="e.g. Cardiologist" required>
            </div>
            <div class="d-flex gap-2">
                <button type="submit" class="btn-primary-hms">💾 Save Doctor</button>
                <a href="${pageContext.request.contextPath}/jsp/viewDoctors.jsp"
                   class="btn btn-outline-secondary">📋 View Doctors</a>
            </div>
        </form>
    </div>
</div>

</body>
</html>
