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
    <title>View Appointments | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header d-flex justify-content-between align-items-center">
        <div>
            <h2>📋 All Appointments</h2>
            <p>List of all scheduled appointments.</p>
        </div>
        <a href="${pageContext.request.contextPath}/jsp/addAppointment.jsp" class="btn-primary-hms">📅 Book New</a>
    </div>

    <div class="hms-card">
        <div class="hms-table-wrap">
            <table class="hms-table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Appointment ID</th>
                        <th>Patient Name</th>
                        <th>Doctor Name</th>
                        <th>Date</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    int rowNum = 1;
                    try (Connection conn = DBConnection.getConnection()) {
                        ResultSet rs = conn.createStatement().executeQuery(
                            "SELECT * FROM appointments ORDER BY appointment_date DESC");
                        while (rs.next()) {
                %>
                    <tr>
                        <td><%= rowNum++ %></td>
                        <td><strong>#<%= rs.getInt("appointment_id") %></strong></td>
                        <td>🧑‍⚕️ <%= rs.getString("patient_name") %></td>
                        <td>🩺 <%= rs.getString("doctor_name") %></td>
                        <td>
                            <span style="background:#e3f2fd;color:#1565c0;padding:.2rem .75rem;
                                         border-radius:20px;font-size:.8rem;font-weight:700;">
                                📆 <%= rs.getDate("appointment_date") %>
                            </span>
                        </td>
                    </tr>
                <%      }
                    } catch (SQLException e) { %>
                    <tr><td colspan="5" class="text-center text-danger">Error: <%= e.getMessage() %></td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
