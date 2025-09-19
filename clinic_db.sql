-- clinic_db.sql
-- Clinic Booking System schema (MySQL)
-- Engine: InnoDB

DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_db;

-- ------------------------------
-- Departments (e.g., Cardiology, Pediatrics)
-- ------------------------------
CREATE TABLE IF NOT EXISTS departments (
  department_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- ------------------------------
-- Specializations (e.g., General Practitioner, ENT)
-- ------------------------------
CREATE TABLE IF NOT EXISTS specializations (
  specialization_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- ------------------------------
-- Doctors
-- One doctor can belong to one department (One-to-Many: department -> doctors)
-- ------------------------------
CREATE TABLE IF NOT EXISTS doctors (
  doctor_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  email VARCHAR(150) UNIQUE,
  phone VARCHAR(30),
  department_id INT,
  hire_date DATE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_doctors_department FOREIGN KEY (department_id)
    REFERENCES departments(department_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Many-to-Many: doctor_specializations (a doctor can have many specializations)
-- ------------------------------
CREATE TABLE IF NOT EXISTS doctor_specializations (
  doctor_id INT NOT NULL,
  specialization_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialization_id),
  CONSTRAINT fk_ds_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_ds_specialization FOREIGN KEY (specialization_id)
    REFERENCES specializations(specialization_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Patients
-- ------------------------------
CREATE TABLE IF NOT EXISTS patients (
  patient_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  date_of_birth DATE,
  gender ENUM('Male','Female','Other') DEFAULT 'Other',
  national_id VARCHAR(50) UNIQUE, -- e.g., national ID / passport
  email VARCHAR(150) UNIQUE,
  phone VARCHAR(30),
  address VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------
-- Users (clinic staff for authentication/authorization)
-- Simple users table with role_id -> roles
-- ------------------------------
CREATE TABLE IF NOT EXISTS roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL UNIQUE -- e.g., 'admin', 'reception', 'doctor'
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(150),
  email VARCHAR(150) UNIQUE,
  role_id INT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id)
    REFERENCES roles(role_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Appointments
-- One patient can have many appointments (One-to-Many)
-- One doctor can have many appointments (One-to-Many)
-- ------------------------------
CREATE TABLE IF NOT EXISTS appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  scheduled_at DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  status ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
  reason VARCHAR(255),
  notes TEXT,
  created_by_user_id INT, -- staff who created the appointment
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointment_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_appointment_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_appointment_creator FOREIGN KEY (created_by_user_id)
    REFERENCES users(user_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  -- ensure no duplicate appointment for same doctor at same time (basic)
  UNIQUE KEY uq_doctor_time (doctor_id, scheduled_at)
) ENGINE=InnoDB;

-- ------------------------------
-- Medical Records (One-to-One or One-to-Many depending)
-- Here: each appointment may have many notes/records -> appointment_records
-- ------------------------------
CREATE TABLE IF NOT EXISTS appointment_records (
  record_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  patient_id INT NOT NULL,
  doctor_id INT,
  summary TEXT,
  diagnosis VARCHAR(255),
  treatment_plan TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_record_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_record_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_record_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Medications / Inventory
-- ------------------------------
CREATE TABLE IF NOT EXISTS medications (
  medication_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  brand VARCHAR(100),
  description TEXT,
  unit_price DECIMAL(10,2) DEFAULT 0.00,
  sku VARCHAR(80) UNIQUE,
  stock_quantity INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------
-- Prescriptions
-- One prescription belongs to an appointment (One-to-One or One-to-Many).
-- Here: an appointment can have multiple prescriptions entries.
-- ------------------------------
CREATE TABLE IF NOT EXISTS prescriptions (
  prescription_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  doctor_id INT NOT NULL,
  patient_id INT NOT NULL,
  instructions TEXT,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_prescription_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_prescription_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(doctor_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT fk_prescription_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Prescription items (many items per prescription)
-- ------------------------------
CREATE TABLE IF NOT EXISTS prescription_items (
  prescription_item_id INT AUTO_INCREMENT PRIMARY KEY,
  prescription_id INT NOT NULL,
  medication_id INT NOT NULL,
  dosage VARCHAR(100),
  frequency VARCHAR(100),
  duration_days INT,
  quantity INT DEFAULT 1,
  CONSTRAINT fk_pi_prescription FOREIGN KEY (prescription_id)
    REFERENCES prescriptions(prescription_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_pi_medication FOREIGN KEY (medication_id)
    REFERENCES medications(medication_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Invoices & Payments (billing)
-- One appointment -> zero/one invoice (One-to-One)
-- ------------------------------
CREATE TABLE IF NOT EXISTS invoices (
  invoice_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT UNIQUE, -- one invoice per appointment (if billed)
  patient_id INT NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('Unpaid','Paid','Partially Paid','Cancelled') NOT NULL DEFAULT 'Unpaid',
  CONSTRAINT fk_invoice_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(appointment_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT fk_invoice_patient FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  method ENUM('Cash','Card','MobileMoney','Insurance') DEFAULT 'Cash',
  reference VARCHAR(150),
  created_by_user_id INT,
  CONSTRAINT fk_payment_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoices(invoice_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_payment_user FOREIGN KEY (created_by_user_id)
    REFERENCES users(user_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------
-- Useful indexes (performance)
-- ------------------------------
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_prescriptions_patient ON prescriptions(patient_id);
CREATE INDEX idx_prescriptions_doctor ON prescriptions(doctor_id);

-- ------------------------------
-- Seed: default roles (e.g., admin, reception, doctor, pharmacist)
-- ------------------------------
INSERT INTO roles (role_name) VALUES ('admin'), ('reception'), ('doctor'), ('pharmacist')
  ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

-- ------------------------------
-- Example usage notes:
-- - One-to-Many: departments -> doctors
-- - One-to-Many: patient -> appointments
-- - Many-to-Many: doctors <-> specializations (doctor_specializations)
-- - One-to-One (logical): appointment -> invoice (via invoices.appointment_id UNIQUE)
-- - One-to-Many: prescription -> prescription_items
-- ------------------------------
