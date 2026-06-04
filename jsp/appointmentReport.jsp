<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.hospital.db.DBConnection" %>
<%
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("admin") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Read filter parameters
    String filterDoctor = request.getParameter("doctor") != null ? request.getParameter("doctor").trim() : "";
    String filterFrom   = request.getParameter("from_date") != null ? request.getParameter("from_date").trim() : "";
    String filterTo     = request.getParameter("to_date") != null ? request.getParameter("to_date").trim() : "";

    // Build dynamic query
    StringBuilder sql = new StringBuilder(
        "SELECT * FROM appointments WHERE 1=1 ");
    if (!filterDoctor.isEmpty()) sql.append("AND doctor_name LIKE ? ");
    if (!filterFrom.isEmpty())   sql.append("AND appointment_date >= ? ");
    if (!filterTo.isEmpty())     sql.append("AND appointment_date <= ? ");
    sql.append("ORDER BY appointment_date DESC");

    java.util.List<String[]> results = new java.util.ArrayList<>();
    java.util.List<String> doctorList = new java.util.ArrayList<>();

    try (Connection conn = DBConnection.getConnection()) {
        // Load doctors for dropdown
        ResultSet dr = conn.createStatement().executeQuery("SELECT name FROM doctors ORDER BY name");
        while (dr.next()) doctorList.add(dr.getString("name"));

        // Run filtered query
        PreparedStatement ps = conn.prepareStatement(sql.toString());
        int idx = 1;
        if (!filterDoctor.isEmpty()) ps.setString(idx++, "%" + filterDoctor + "%");
        if (!filterFrom.isEmpty())   ps.setString(idx++, filterFrom);
        if (!filterTo.isEmpty())     ps.setString(idx++, filterTo);

        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            results.add(new String[]{
                String.valueOf(rs.getInt("appointment_id")),
                rs.getString("patient_name"),
                rs.getString("doctor_name"),
                String.valueOf(rs.getDate("appointment_date"))
            });
        }
    } catch (SQLException e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Appointment Report | HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        @media print {
            .no-print { display: none !important; }
            .hms-navbar { display: none !important; }
            .print-header { display: block !important; }
            body { background: #fff !important; }
            .hms-card { box-shadow: none !important; border: 1px solid #ccc !important; }
        }
        .print-header {
            display: none;
            text-align: center;
            margin-bottom: 1.5rem;
        }
        .print-header h2 { font-size: 1.4rem; font-weight: 800; }
        .print-header p  { font-size: .85rem; color: #666; }
        .filter-card {
            background: #f0f4ff;
            border-radius: 12px;
            padding: 1.25rem 1.5rem;
            margin-bottom: 1.5rem;
            border: 1px solid var(--border);
        }
        .result-count {
            font-size: .85rem; font-weight: 700;
            color: var(--muted); margin-bottom: .75rem;
        }
        .btn-print {
            background: linear-gradient(135deg, #2e7d32, #43a047);
            color: #fff; border: none; border-radius: 8px;
            padding: .6rem 1.5rem; font-weight: 700;
            font-size: .9rem; cursor: pointer;
            box-shadow: 0 3px 10px rgba(46,125,50,.3);
            transition: opacity .2s;
        }
        .btn-print:hover { opacity: .9; }
        .btn-reset {
            background: #fff; color: var(--text);
            border: 1.5px solid var(--border); border-radius: 8px;
            padding: .6rem 1.25rem; font-weight: 700;
            font-size: .9rem; cursor: pointer; text-decoration: none;
        }
    </style>
</head>
<body>

<%@ include file="navbar.jsp" %>

<!-- Print Header (only visible when printing) -->
<div class="print-header">
    <h2>🏥 Hospital Management System</h2>
    <p>Appointment Report &nbsp;|&nbsp; Generated on: <%= new java.util.Date() %></p>
    <% if (!filterDoctor.isEmpty() || !filterFrom.isEmpty() || !filterTo.isEmpty()) { %>
        <p>
            <% if (!filterDoctor.isEmpty()) { %>Doctor: <strong><%= filterDoctor %></strong> &nbsp;<% } %>
            <% if (!filterFrom.isEmpty())   { %>From: <strong><%= filterFrom %></strong> &nbsp;<% } %>
            <% if (!filterTo.isEmpty())     { %>To: <strong><%= filterTo %></strong><% } %>
        </p>
    <% } %>
</div>

<div class="page-wrapper">
    <div class="page-header d-flex justify-content-between align-items-center no-print">
        <div>
            <h2>📋 Appointment Report</h2>
            <p>Search, filter and print appointment records.</p>
        </div>
        <button class="btn-print" onclick="window.print()">🖨️ Print Report</button>
    </div>

    <!-- ── Filter Form ── -->
    <div class="filter-card no-print">
        <form method="get" action="" class="hms-form">
            <div style="display:grid;grid-template-columns:1fr 1fr 1fr auto;gap:1rem;align-items:end;">
                <div>
                    <label class="form-label">Filter by Doctor</label>
                    <select name="doctor" class="form-select">
                        <option value="">-- All Doctors --</option>
                        <% for (String d : doctorList) { %>
                            <option value="<%= d %>" <%= d.equals(filterDoctor) ? "selected" : "" %>><%= d %></option>
                        <% } %>
                    </select>
                </div>
                <div>
                    <label class="form-label">From Date</label>
                    <input type="date" name="from_date" class="form-control"
                           value="<%= filterFrom %>">
                </div>
                <div>
                    <label class="form-label">To Date</label>
                    <input type="date" name="to_date" class="form-control"
                           value="<%= filterTo %>">
                </div>
                <div style="display:flex;gap:.5rem;">
                    <button type="submit" class="btn-primary-hms">🔍 Search</button>
                    <a href="appointmentReport.jsp" class="btn-reset">✖ Reset</a>
                </div>
            </div>
        </form>
    </div>

    <!-- ── Results Table ── -->
    <div class="hms-card">
        <div class="result-count no-print">
            Found <strong><%= results.size() %></strong> appointment(s)
            <% if (!filterDoctor.isEmpty() || !filterFrom.isEmpty() || !filterTo.isEmpty()) { %>
                &nbsp;—&nbsp;
                <% if (!filterDoctor.isEmpty()) { %>Doctor: <strong><%= filterDoctor %></strong>&nbsp;<% } %>
                <% if (!filterFrom.isEmpty())   { %>From: <strong><%= filterFrom %></strong>&nbsp;<% } %>
                <% if (!filterTo.isEmpty())     { %>To: <strong><%= filterTo %></strong><% } %>
            <% } %>
        </div>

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
                <% if (results.isEmpty()) { %>
                    <tr>
                        <td colspan="5" style="text-align:center;padding:2rem;color:var(--muted);">
                            😕 No appointments found for the selected filters.
                        </td>
                    </tr>
                <% } else {
                    int rowNum = 1;
                    for (String[] a : results) { %>
                    <tr>
                        <td><%= rowNum++ %></td>
                        <td><strong>#<%= a[0] %></strong></td>
                        <td>🧑‍⚕️ <%= a[1] %></td>
                        <td>🩺 <%= a[2] %></td>
                        <td>
                            <span style="background:#e3f2fd;color:#1565c0;padding:.2rem .75rem;
                                         border-radius:20px;font-size:.8rem;font-weight:700;">
                                📆 <%= a[3] %>
                            </span>
                        </td>
                    </tr>
                <% }} %>
                </tbody>
            </table>
        </div>

        <!-- Print footer -->
        <div style="display:none;" class="print-footer">
            <p style="text-align:right;font-size:.8rem;color:#999;margin-top:1rem;">
                Total Records: <%= results.size() %> &nbsp;|&nbsp; HMS - Hospital Management System
            </p>
        </div>
    </div>
</div>

</body>
</html>
