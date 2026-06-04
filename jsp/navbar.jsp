<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<nav class="hms-navbar">
    <a href="${pageContext.request.contextPath}/jsp/dashboard.jsp" class="brand">
        &#127973; <span>HMS</span>&nbsp;Portal
    </a>
    <ul class="nav-links">
        <li><a href="${pageContext.request.contextPath}/jsp/dashboard.jsp">&#127968; Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/addPatient.jsp">&#10133; Add Patient</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/viewPatients.jsp">Patients</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/addDoctor.jsp">&#10133; Add Doctor</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/viewDoctors.jsp">Doctors</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/addAppointment.jsp">&#128197; Book</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/viewAppointments.jsp">Appointments</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/appointmentReport.jsp" style="background:rgba(46,125,50,.25);color:#c8e6c9;">&#128203; Appt Report</a></li>
        <li><a href="${pageContext.request.contextPath}/jsp/patientReport.jsp" style="background:rgba(26,115,232,.25);color:#90caf9;">&#129657; Patient Report</a></li>
        <li><a href="${pageContext.request.contextPath}/LogoutServlet" class="logout-btn">Logout</a></li>
    </ul>
</nav>
