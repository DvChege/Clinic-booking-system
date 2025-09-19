

# Clinic Booking System – Database Management Project

## 📌 Project Overview

This project implements a **relational database management system (DBMS)** for a **Clinic Booking System** using **MySQL**.
The database is designed to handle **appointments, doctors, patients, prescriptions, medical records, billing, and payments** while ensuring **data integrity** and supporting **real-world clinic operations**.

---

## 🎯 Objectives

* Design and implement a **full-featured relational database**.
* Define **well-structured tables** with constraints.
* Model **real-world relationships** between entities.
* Provide an SQL schema that can be executed directly in MySQL.

---

## 🏥 Use Case – Clinic Booking System

The system covers:

* **Doctors & Specializations**
* **Patients & Medical Records**
* **Appointments & Prescriptions**
* **Billing & Payments**
* **Staff (Users & Roles)**

---

## 🗂️ Database Schema

### Key Entities

* **Departments** – Organize doctors by departments.
* **Doctors** – Each doctor belongs to one department and may have multiple specializations.
* **Patients** – Stores personal and medical details.
* **Appointments** – Connects patients with doctors for scheduled visits.
* **Prescriptions & Medications** – Manage treatments and prescriptions.
* **Invoices & Payments** – Handle billing and financial records.
* **Users & Roles** – Manage staff accounts and access control.

---

## 🔗 Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : "has"
    DOCTORS }o--o{ SPECIALIZATIONS : "qualified in"
    PATIENTS ||--o{ APPOINTMENTS : "books"
    DOCTORS ||--o{ APPOINTMENTS : "consults"
    APPOINTMENTS ||--|{ PRESCRIPTIONS : "issues"
    PRESCRIPTIONS ||--o{ PRESCRIPTION_ITEMS : "contains"
    MEDICATIONS ||--o{ PRESCRIPTION_ITEMS : "used in"
    APPOINTMENTS ||--|| INVOICES : "generates"
    INVOICES ||--o{ PAYMENTS : "settled by"
    USERS ||--o{ APPOINTMENTS : "created by"
    ROLES ||--o{ USERS : "assigns"
```

---

## ⚙️ Implementation Details

* **Database Engine:** MySQL (InnoDB)
* **Character Set:** `utf8mb4`
* **Constraints Used:**

  * `PRIMARY KEY` – Unique identifiers
  * `FOREIGN KEY` – Referential integrity
  * `NOT NULL` – Mandatory fields
  * `UNIQUE` – Prevent duplicate values
  * `ENUM` – Restrict allowed values

---

## 🚀 How to Run

```bash
mysql -u your_username -p < clinic_db.sql
USE clinic_db;
```

---

## 📊 Example Queries

```sql
-- List all doctors in a department
SELECT d.first_name, d.last_name, dep.name AS department
FROM doctors d
JOIN departments dep ON d.department_id = dep.department_id;

-- Find all appointments for a patient
SELECT a.appointment_id, a.scheduled_at, doc.first_name, doc.last_name
FROM appointments a
JOIN doctors doc ON a.doctor_id = doc.doctor_id
WHERE a.patient_id = 1;
```

---

## ✅ Deliverables

* `clinic_db.sql` – Complete SQL schema with tables, constraints, and relationships.
* `README.md` – Documentation & ERD.

---

## 📖 Learning Outcomes

* Translate **ERD into SQL schema**.
* Apply **constraints and relationships** effectively.
* Design **real-world databases**.
* Improve **SQL querying skills**.

---

## 👨‍💻 Author

**Bashir Chege**
Software Development Student – KCA University


