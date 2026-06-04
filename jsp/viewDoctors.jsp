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
    <title>View Doctors | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header d-flex justify-content-between align-items-center">
        <div>
            <h2>👨‍⚕️ All Doctors</h2>
            <p>List of all registered doctors.</p>
        </div>
        <a href="${pageContext.request.contextPath}/jsp/addDoctor.jsp" class="btn-primary-hms">➕ Add Doctor</a>
    </div>

    <div class="hms-card">
        <div class="hms-table-wrap">
            <table class="hms-table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Doctor ID</th>
                        <th>Name</th>
                        <th>Specialization</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    int rowNum = 1;
                    try (Connection conn = DBConnection.getConnection()) {
                        ResultSet rs = conn.createStatement()
                                          .executeQuery("SELECT * FROM doctors ORDER BY doctor_id");
                        while (rs.next()) {
                %>
                    <tr>
                        <td><%= rowNum++ %></td>
                        <td><strong>#<%= rs.getInt("doctor_id") %></strong></td>
                        <td>🩺 <%= rs.getString("name") %></td>
                        <td><span style="background:#e8f5e9;color:#2e7d32;padding:.2rem .7rem;border-radius:20px;font-size:.8rem;font-weight:700;">
                            <%= rs.getString("specialization") %>
                        </span></td>
                    </tr>
                <%      }
                    } catch (SQLException e) { %>
                    <tr><td colspan="4" class="text-center text-danger">Error: <%= e.getMessage() %></td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
