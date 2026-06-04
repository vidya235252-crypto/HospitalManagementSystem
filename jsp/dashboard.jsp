<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.hospital.db.DBConnection" %>
<%
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("admin") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int patientCount = 0, doctorCount = 0, apptCount = 0, todayCount = 0;
    // For chart — appointments per last 7 days
    java.util.LinkedHashMap<String, Integer> chartData = new java.util.LinkedHashMap<>();
    // Today's appointments list
    java.util.List<String[]> todayAppts = new java.util.ArrayList<>();
    // Recent 5 appointments
    java.util.List<String[]> recentAppts = new java.util.ArrayList<>();

    try (Connection conn = DBConnection.getConnection()) {
        // Counts
        ResultSet r1 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM patients");
        if (r1.next()) patientCount = r1.getInt(1);

        ResultSet r2 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM doctors");
        if (r2.next()) doctorCount = r2.getInt(1);

        ResultSet r3 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM appointments");
        if (r3.next()) apptCount = r3.getInt(1);

        ResultSet r4 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM appointments WHERE appointment_date = CURDATE()");
        if (r4.next()) todayCount = r4.getInt(1);

        // Last 7 days chart data
        ResultSet r5 = conn.createStatement().executeQuery(
            "SELECT DATE(appointment_date) as appt_date, COUNT(*) as cnt " +
            "FROM appointments WHERE appointment_date >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) " +
            "GROUP BY DATE(appointment_date) ORDER BY appt_date ASC");
        while (r5.next()) {
            chartData.put(r5.getString("appt_date"), r5.getInt("cnt"));
        }

        // Today's appointments
        PreparedStatement ps1 = conn.prepareStatement(
            "SELECT patient_name, doctor_name, appointment_date FROM appointments WHERE appointment_date = CURDATE() ORDER BY appointment_id DESC");
        ResultSet r6 = ps1.executeQuery();
        while (r6.next()) {
            todayAppts.add(new String[]{r6.getString("patient_name"), r6.getString("doctor_name"), r6.getString("appointment_date")});
        }

        // Recent 5 appointments
        ResultSet r7 = conn.createStatement().executeQuery(
            "SELECT patient_name, doctor_name, appointment_date FROM appointments ORDER BY appointment_id DESC LIMIT 5");
        while (r7.next()) {
            recentAppts.add(new String[]{r7.getString("patient_name"), r7.getString("doctor_name"), r7.getString("appointment_date")});
        }

    } catch (SQLException e) { e.printStackTrace(); }

    // Build chart labels and values for JS
    StringBuilder chartLabels = new StringBuilder();
    StringBuilder chartValues = new StringBuilder();
    for (java.util.Map.Entry<String, Integer> entry : chartData.entrySet()) {
        chartLabels.append("'").append(entry.getKey()).append("',");
        chartValues.append(entry.getValue()).append(",");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <style>
        .today-badge {
            background: #fff3e0; color: #e65100;
            padding: .2rem .7rem; border-radius: 20px;
            font-size: .78rem; font-weight: 700;
        }
        .section-title {
            font-size: 1rem; font-weight: 800;
            color: var(--secondary); margin-bottom: 1rem;
            padding-bottom: .5rem; border-bottom: 2px solid var(--border);
        }
        .chart-wrap { position: relative; height: 220px; }
        .empty-msg { text-align:center; color:var(--muted); padding: 2rem; font-size:.9rem; }
    </style>
</head>
<body>

<%@ include file="navbar.jsp" %>

<div class="page-wrapper">
    <div class="page-header">
        <h2>Welcome, <%= sess.getAttribute("admin") %> 👋</h2>
        <p>Hospital Management System — Admin Dashboard</p>
    </div>

    <!-- ── Stat Cards ── -->
    <div class="stats-grid" style="grid-template-columns: repeat(auto-fit,minmax(180px,1fr));">
        <div class="stat-card">
            <div class="stat-icon">🧑‍⚕️</div>
            <div class="stat-info"><h3><%= patientCount %></h3><p>Total Patients</p></div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">👨‍⚕️</div>
            <div class="stat-info"><h3><%= doctorCount %></h3><p>Total Doctors</p></div>
        </div>
        <div class="stat-card">
            <div class="stat-icon">📅</div>
            <div class="stat-info"><h3><%= apptCount %></h3><p>Total Appointments</p></div>
        </div>
        <div class="stat-card" style="border-left-color:#e65100;">
            <div class="stat-icon" style="background:#fff3e0;">🌅</div>
            <div class="stat-info"><h3 style="color:#e65100;"><%= todayCount %></h3><p>Today's Appointments</p></div>
        </div>
    </div>

    <!-- ── Chart + Today's Appointments ── -->
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:1.25rem;margin-bottom:1.25rem;">

        <!-- Chart -->
        <div class="hms-card">
            <div class="section-title">📊 Appointments — Last 7 Days</div>
            <div class="chart-wrap">
                <canvas id="apptChart"></canvas>
            </div>
        </div>

        <!-- Today's Appointments -->
        <div class="hms-card">
            <div class="section-title">🌅 Today's Appointments</div>
            <% if (todayAppts.isEmpty()) { %>
                <div class="empty-msg">😴 No appointments scheduled for today.</div>
            <% } else { %>
                <div class="hms-table-wrap">
                    <table class="hms-table">
                        <thead><tr><th>Patient</th><th>Doctor</th></tr></thead>
                        <tbody>
                        <% for (String[] a : todayAppts) { %>
                            <tr>
                                <td>🧑‍⚕️ <%= a[0] %></td>
                                <td>🩺 <%= a[1] %></td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

    <!-- ── Recent Appointments ── -->
    <div class="hms-card" style="margin-bottom:1.25rem;">
        <div class="section-title">🕐 Recent Appointments</div>
        <% if (recentAppts.isEmpty()) { %>
            <div class="empty-msg">No appointments found.</div>
        <% } else { %>
            <div class="hms-table-wrap">
                <table class="hms-table">
                    <thead>
                        <tr><th>#</th><th>Patient</th><th>Doctor</th><th>Date</th></tr>
                    </thead>
                    <tbody>
                    <% int i = 1; for (String[] a : recentAppts) { %>
                        <tr>
                            <td><%= i++ %></td>
                            <td>🧑‍⚕️ <%= a[0] %></td>
                            <td>🩺 <%= a[1] %></td>
                            <td><span class="today-badge">📆 <%= a[2] %></span></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <!-- ── Quick Actions ── -->
    <div class="hms-card">
        <div class="section-title">⚡ Quick Actions</div>
        <div class="quick-actions">
            <a href="${pageContext.request.contextPath}/jsp/addPatient.jsp" class="action-btn"><span class="action-icon">➕</span>Add Patient</a>
            <a href="${pageContext.request.contextPath}/jsp/viewPatients.jsp" class="action-btn"><span class="action-icon">🧑‍⚕️</span>View Patients</a>
            <a href="${pageContext.request.contextPath}/jsp/addDoctor.jsp" class="action-btn"><span class="action-icon">➕</span>Add Doctor</a>
            <a href="${pageContext.request.contextPath}/jsp/viewDoctors.jsp" class="action-btn"><span class="action-icon">👨‍⚕️</span>View Doctors</a>
            <a href="${pageContext.request.contextPath}/jsp/addAppointment.jsp" class="action-btn"><span class="action-icon">📅</span>Book Appointment</a>
            <a href="${pageContext.request.contextPath}/jsp/appointmentReport.jsp" class="action-btn" style="background:linear-gradient(135deg,#2e7d32,#43a047);"><span class="action-icon">📋</span>Appt Report</a>
            <a href="${pageContext.request.contextPath}/jsp/patientReport.jsp" class="action-btn" style="background:linear-gradient(135deg,#1565c0,#1a73e8);"><span class="action-icon">🧑‍⚕️</span>Patient Report</a>
        </div>
    </div>
</div>

<script>
    const labels = [<%= chartLabels %>];
    const values = [<%= chartValues %>];

    const ctx = document.getElementById('apptChart').getContext('2d');
    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: labels.length ? labels : ['No data'],
            datasets: [{
                label: 'Appointments',
                data: values.length ? values : [0],
                backgroundColor: 'rgba(26,115,232,0.7)',
                borderColor: 'rgba(26,115,232,1)',
                borderWidth: 2,
                borderRadius: 6
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                y: { beginAtZero: true, ticks: { stepSize: 1 } },
                x: { ticks: { font: { size: 11 } } }
            }
        }
    });
</script>

</body>
</html>
