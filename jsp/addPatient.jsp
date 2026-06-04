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
    <title>Add Patient | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header">
        <h2>➕ Add New Patient</h2>
        <p>Fill in the form below to register a new patient.</p>
    </div>

    <% if ("1".equals(request.getParameter("error"))) { %>
        <div class="hms-alert hms-alert-danger">⚠️ Failed to add patient. Please try again.</div>
    <% } %>

    <div class="hms-card" style="max-width:550px;">
        <form action="${pageContext.request.contextPath}/AddPatientServlet" method="post" class="hms-form">
            <div class="mb-3">
                <label class="form-label">Patient Name</label>
                <input type="text" name="name" class="form-control"
                       placeholder="e.g. Ravi Kumar" required>
            </div>
            <div class="mb-3">
                <label class="form-label">Age</label>
                <input type="number" name="age" class="form-control"
                       placeholder="e.g. 35" min="1" max="120" required>
            </div>
            <div class="mb-3">
                <label class="form-label">Gender</label>
                <select name="gender" class="form-select" required>
                    <option value="" disabled selected>Select gender</option>
                    <option value="Male">Male</option>
                    <option value="Female">Female</option>
                    <option value="Other">Other</option>
                </select>
            </div>
            <div class="mb-4">
                <label class="form-label">Disease / Condition</label>
                <input type="text" name="disease" class="form-control"
                       placeholder="e.g. Diabetes" required>
            </div>
            <div class="d-flex gap-2">
                <button type="submit" class="btn-primary-hms">💾 Save Patient</button>
                <a href="${pageContext.request.contextPath}/jsp/viewPatients.jsp"
                   class="btn btn-outline-secondary">📋 View Patients</a>
            </div>
        </form>
    </div>
</div>

</body>
</html>
