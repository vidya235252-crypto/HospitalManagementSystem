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
    <title>Book Appointment | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header">
        <h2>📅 Book Appointment</h2>
        <p>Schedule an appointment for a patient with a doctor.</p>
    </div>

    <% if ("1".equals(request.getParameter("error"))) { %>
        <div class="hms-alert hms-alert-danger">⚠️ Failed to book appointment. Please try again.</div>
    <% } %>

    <div class="hms-card" style="max-width:550px;">
        <form action="${pageContext.request.contextPath}/AddAppointmentServlet" method="post" class="hms-form">

            <!-- Patient dropdown from DB -->
            <div class="mb-3">
                <label class="form-label">Select Patient</label>
                <select name="patient_name" class="form-select" required>
                    <option value="" disabled selected>-- Choose Patient --</option>
                    <%
                        try (Connection conn = DBConnection.getConnection()) {
                            ResultSet rs = conn.createStatement()
                                              .executeQuery("SELECT name FROM patients ORDER BY name");
                            while (rs.next()) {
                    %>
                        <option value="<%= rs.getString("name") %>"><%= rs.getString("name") %></option>
                    <%      }
                        } catch (SQLException e) { /* ignore */ }
                    %>
                </select>
            </div>

            <!-- Doctor dropdown from DB -->
            <div class="mb-3">
                <label class="form-label">Select Doctor</label>
                <select name="doctor_name" class="form-select" required>
                    <option value="" disabled selected>-- Choose Doctor --</option>
                    <%
                        try (Connection conn2 = DBConnection.getConnection()) {
                            ResultSet rs2 = conn2.createStatement()
                                                 .executeQuery("SELECT name FROM doctors ORDER BY name");
                            while (rs2.next()) {
                    %>
                        <option value="<%= rs2.getString("name") %>"><%= rs2.getString("name") %></option>
                    <%      }
                        } catch (SQLException e) { /* ignore */ }
                    %>
                </select>
            </div>

            <div class="mb-4">
                <label class="form-label">Appointment Date</label>
                <input type="date" name="appointment_date" class="form-control" required>
            </div>

            <div class="d-flex gap-2">
                <button type="submit" class="btn-primary-hms">📅 Book Appointment</button>
                <a href="${pageContext.request.contextPath}/jsp/viewAppointments.jsp"
                   class="btn btn-outline-secondary">📋 View Appointments</a>
            </div>
        </form>
    </div>
</div>

</body>
</html>
