# 🏥 Hospital Management System

A web-based Hospital Management System built as a college mini project using **Java Servlets, JSP, JDBC, MySQL and Bootstrap 5**. No frameworks — just pure Java EE the way it was meant to be learned.

---

##  What is this?

Managing hospital records manually with paper registers is messy. This project replaces that with a simple web app where an admin can handle everything from a browser — patients, doctors, appointments, and reports — all in one place.

It's not trying to be a full enterprise system. It's a clean, working mini project that covers the fundamentals well.

---

##  Features

-  **Admin Login** — session-based auth, protected pages
-  **Patient Management** — add and view patient records
-  **Doctor Management** — add and view doctors with specializations
-  **Appointment Booking** — book appointments with dynamic dropdowns
-  **Dashboard** — live stats, today's appointments, bar chart of last 7 days
-  **Appointment Report** — filter by doctor and date range, printable
-  **Patient Report** — search by name, printable
-  **Logout** — session invalidation

---

##  Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Java 17 |
| Backend | Servlets + JSP (Java EE) |
| Database | MySQL 8 + JDBC |
| Frontend | Bootstrap 5 + Chart.js |
| Server | Apache Tomcat 9 |
| Build | Apache Maven |

> No Spring. No Hibernate. No shortcuts. Just raw Java EE — which makes it great for actually understanding how things work under the hood.

---

##  Project Structure

```
HospitalManagementSystem/
├── pom.xml
├── hospital_db.sql
└── src/main/
    ├── java/com/hospital/
    │   ├── db/
    │   │   └── DBConnection.java
    │   └── servlet/
    │       ├── LoginServlet.java
    │       ├── LogoutServlet.java
    │       ├── AddPatientServlet.java
    │       ├── AddDoctorServlet.java
    │       └── AddAppointmentServlet.java
    └── webapp/
        ├── login.jsp
        ├── css/style.css
        ├── WEB-INF/web.xml
        └── jsp/
            ├── navbar.jsp
            ├── dashboard.jsp
            ├── addPatient.jsp
            ├── viewPatients.jsp
            ├── addDoctor.jsp
            ├── viewDoctors.jsp
            ├── addAppointment.jsp
            ├── viewAppointments.jsp
            ├── appointmentReport.jsp
            └── patientReport.jsp
```

---

##  Getting Started

### Prerequisites

Make sure you have these installed:

- [Java JDK 17](https://adoptium.net)
- [Apache Maven 3.8+](https://maven.apache.org/download.cgi)
- [Apache Tomcat 9](https://tomcat.apache.org/download-90.cgi)
- [MySQL 8](https://dev.mysql.com/downloads/mysql/)

### 1. Set up the database

Open MySQL and run the SQL file:

```bash
mysql -u root -p < hospital_db.sql
```

This creates the `hospital_db` database with all 4 tables and sample data.

### 2. Update DB credentials

Open `src/main/java/com/hospital/db/DBConnection.java` and set your MySQL password:

```java
private static final String PASSWORD = "your_password_here";
```

### 3. Build the project

```bash
mvn clean package
```

This generates `target/HospitalManagementSystem.war`

### 4. Deploy to Tomcat

Copy the WAR file to Tomcat's webapps folder:

```bash
# Windows
copy target\HospitalManagementSystem.war C:\tomcat\webapps\

# Mac/Linux
cp target/HospitalManagementSystem.war /opt/tomcat/webapps/
```

Start Tomcat and wait ~15 seconds for it to deploy.

### 5. Open the app

```
http://localhost:8080/HospitalManagementSystem/login.jsp
```

**Default credentials:** `admin` / `admin123`

---

## Database Schema

```sql
-- 4 tables
admin         (id, username, password)
patients      (patient_id, name, age, gender, disease)
doctors       (doctor_id, name, specialization)
appointments  (appointment_id, patient_name, doctor_name, appointment_date)
```

---

## How it works

The project follows the **MVC pattern**:

```
User fills a form (JSP / View)
        ↓
Servlet receives the request (Controller)
        ↓
JDBC executes SQL on MySQL (Model)
        ↓
Servlet redirects to JSP
        ↓
JSP fetches data and renders HTML
```

Every protected page checks for a valid `HttpSession`. If you're not logged in, you get redirected to login — no exceptions.

---

## Pages

| Page | URL |
|------|-----|
| Login | `/login.jsp` |
| Dashboard | `/jsp/dashboard.jsp` |
| Add Patient | `/jsp/addPatient.jsp` |
| View Patients | `/jsp/viewPatients.jsp` |
| Add Doctor | `/jsp/addDoctor.jsp` |
| View Doctors | `/jsp/viewDoctors.jsp` |
| Book Appointment | `/jsp/addAppointment.jsp` |
| View Appointments | `/jsp/viewAppointments.jsp` |
| Appointment Report | `/jsp/appointmentReport.jsp` |
| Patient Report | `/jsp/patientReport.jsp` |

---

##  Contributing

This is a college mini project so the scope is intentionally limited — but feel free to fork it and extend it. Some ideas:

- Edit / delete records
- Patient login portal
- PDF report export
- Spring Boot migration

---

##  License

This project is open source and available under the [MIT License](LICENSE).

---

*Built with and way too many Tomcat restarts.*
