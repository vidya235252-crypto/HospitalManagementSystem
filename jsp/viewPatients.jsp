<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.hospital.db.DBConnection" %>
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
    <title>View Patients | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header d-flex justify-content-between align-items-center">
        <div>
            <h2>🧑‍⚕️ All Patients</h2>
            <p>List of all registered patients.</p>
        </div>
        <a href="${pageContext.request.contextPath}/jsp/addPatient.jsp" class="btn-primary-hms">➕ Add Patient</a>
    </div>

    <div class="hms-card">
        <div class="hms-table-wrap">
            <table class="hms-table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Patient ID</th>
                        <th>Name</th>
                        <th>Age</th>
                        <th>Gender</th>
                        <th>Disease</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    int rowNum = 1;
                    try (Connection conn = DBConnection.getConnection()) {
                        String sql = "SELECT * FROM patients ORDER BY patient_id";
                        ResultSet rs = conn.createStatement().executeQuery(sql);
                        while (rs.next()) {
                            String gender = rs.getString("gender");
                            String badgeClass = "Male".equals(gender) ? "badge-male" : "badge-female";
                %>
                    <tr>
                        <td><%= rowNum++ %></td>
                        <td><strong>#<%= rs.getInt("patient_id") %></strong></td>
                        <td><%= rs.getString("name") %></td>
                        <td><%= rs.getInt("age") %></td>
                        <td><span class="badge-gender <%= badgeClass %>"><%= gender %></span></td>
                        <td><%= rs.getString("disease") %></td>
                    </tr>
                <%      }
                    } catch (SQLException e) { %>
                    <tr><td colspan="6" class="text-center text-danger">Error loading patients: <%= e.getMessage() %></td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
