<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.hospital.db.DBConnection" %>
<%
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("admin") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String searchName = request.getParameter("name") != null ? request.getParameter("name").trim() : "";

    java.util.List<String[]> results = new java.util.ArrayList<>();

    try (Connection conn = DBConnection.getConnection()) {
        String sql = "SELECT * FROM patients WHERE 1=1 ";
        if (!searchName.isEmpty()) sql += "AND name LIKE ? ";
        sql += "ORDER BY patient_id ASC";

        PreparedStatement ps = conn.prepareStatement(sql);
        if (!searchName.isEmpty()) ps.setString(1, "%" + searchName + "%");

        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            results.add(new String[]{
                String.valueOf(rs.getInt("patient_id")),
                rs.getString("name"),
                String.valueOf(rs.getInt("age")),
                rs.getString("gender"),
                rs.getString("disease")
            });
        }
    } catch (SQLException e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Report | HMS</title>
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
        .print-header { display: none; text-align: center; margin-bottom: 1.5rem; }
        .print-header h2 { font-size: 1.4rem; font-weight: 800; }
        .print-header p  { font-size: .85rem; color: #666; }
        .filter-card {
            background: #f0f4ff; border-radius: 12px;
            padding: 1.25rem 1.5rem; margin-bottom: 1.5rem;
            border: 1px solid var(--border);
        }
        .result-count { font-size: .85rem; font-weight: 700; color: var(--muted); margin-bottom: .75rem; }
        .btn-print {
            background: linear-gradient(135deg, #2e7d32, #43a047);
            color: #fff; border: none; border-radius: 8px;
            padding: .6rem 1.5rem; font-weight: 700; font-size: .9rem;
            cursor: pointer; box-shadow: 0 3px 10px rgba(46,125,50,.3);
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

<!-- Print Header -->
<div class="print-header">
    <h2>&#127973; Hospital Management System</h2>
    <p>Patient Report &nbsp;|&nbsp; Generated on: <%= new java.util.Date() %></p>
    <% if (!searchName.isEmpty()) { %>
        <p>Search: <strong><%= searchName %></strong></p>
    <% } %>
</div>

<div class="page-wrapper">
    <div class="page-header d-flex justify-content-between align-items-center no-print">
        <div>
            <h2>&#129657; Patient Report</h2>
            <p>Search and print patient records.</p>
        </div>
        <button class="btn-print" onclick="window.print()">&#128424; Print Report</button>
    </div>

    <!-- Filter Form -->
    <div class="filter-card no-print">
        <form method="get" action="" class="hms-form">
            <div style="display:flex;gap:1rem;align-items:flex-end;">
                <div style="flex:1;">
                    <label class="form-label">Search by Patient Name</label>
                    <input type="text" name="name" class="form-control"
                           placeholder="e.g. Ravi Kumar"
                           value="<%= searchName %>">
                </div>
                <div style="display:flex;gap:.5rem;">
                    <button type="submit" class="btn-primary-hms">&#128269; Search</button>
                    <a href="patientReport.jsp" class="btn-reset">&#10006; Reset</a>
                </div>
            </div>
        </form>
    </div>

    <!-- Results Table -->
    <div class="hms-card">
        <div class="result-count no-print">
            Found <strong><%= results.size() %></strong> patient(s)
            <% if (!searchName.isEmpty()) { %>
                &nbsp;&#8212;&nbsp; Name contains: <strong><%= searchName %></strong>
            <% } %>
        </div>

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
                <% if (results.isEmpty()) { %>
                    <tr>
                        <td colspan="6" style="text-align:center;padding:2rem;color:var(--muted);">
                            &#128533; No patients found matching "<%= searchName %>".
                        </td>
                    </tr>
                <% } else {
                    int rowNum = 1;
                    for (String[] p : results) {
                        String badgeClass = "Male".equals(p[3]) ? "badge-male" : "badge-female";
                %>
                    <tr>
                        <td><%= rowNum++ %></td>
                        <td><strong>#<%= p[0] %></strong></td>
                        <td>&#129657; <%= p[1] %></td>
                        <td><%= p[2] %></td>
                        <td><span class="badge-gender <%= badgeClass %>"><%= p[3] %></span></td>
                        <td><%= p[4] %></td>
                    </tr>
                <% }} %>
                </tbody>
            </table>
        </div>

        <div style="display:none;" class="print-footer">
            <p style="text-align:right;font-size:.8rem;color:#999;margin-top:1rem;">
                Total Records: <%= results.size() %> &nbsp;|&nbsp; HMS - Hospital Management System
            </p>
        </div>
    </div>
</div>

</body>
</html>
