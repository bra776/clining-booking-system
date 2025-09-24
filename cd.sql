-- 

DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db
  CHARACTER SET = 'utf8mb4'
  COLLATE = 'utf8mb4_general_ci';
USE clinic_db;


CREATE TABLE specialties (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE doctors (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30),
  specialty_id INT UNSIGNED,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_doctors_specialty FOREIGN KEY (specialty_id)
    REFERENCES specialties(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE patients (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  national_id VARCHAR(50) UNIQUE,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(30),
  address VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE rooms (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  room_number VARCHAR(20) NOT NULL UNIQUE,
  floor INT,
  type ENUM('consultation','treatment','surgery','other') DEFAULT 'consultation',
  notes TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE services (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE appointments (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  doctor_id INT UNSIGNED,
  room_id INT UNSIGNED,
  appointment_datetime DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  status ENUM('scheduled','checked_in','in_progress','completed','cancelled') DEFAULT 'scheduled',
  reason VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointments_patient FOREIGN KEY (patient_id)
    REFERENCES patients(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_appointments_doctor FOREIGN KEY (doctor_id)
    REFERENCES doctors(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT fk_appointments_room FOREIGN KEY (room_id)
    REFERENCES rooms(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  UNIQUE KEY ux_doctor_appointment_time (doctor_id, appointment_datetime)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE appointment_services (
  appointment_id INT UNSIGNED NOT NULL,
  service_id INT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  price_override DECIMAL(10,2) DEFAULT NULL,
  PRIMARY KEY (appointment_id, service_id),
  CONSTRAINT fk_as_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_as_service FOREIGN KEY (service_id)
    REFERENCES services(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE medications (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  manufacturer VARCHAR(200),
  sku VARCHAR(100) UNIQUE,
  description TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-

CREATE TABLE prescriptions (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  appointment_id INT UNSIGNED,
  issued_by_doctor_id INT UNSIGNED,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  CONSTRAINT fk_prescriptions_patient FOREIGN KEY (patient_id)
    REFERENCES patients(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_prescriptions_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT fk_prescriptions_doctor FOREIGN KEY (issued_by_doctor_id)
    REFERENCES doctors(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE prescription_medications (
  prescription_id INT UNSIGNED NOT NULL,
  medication_id INT UNSIGNED NOT NULL,
  dosage VARCHAR(100) NOT NULL,
  frequency VARCHAR(100),
  duration_days INT,
  PRIMARY KEY (prescription_id, medication_id),
  CONSTRAINT fk_pm_prescription FOREIGN KEY (prescription_id)
    REFERENCES prescriptions(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_pm_medication FOREIGN KEY (medication_id)
    REFERENCES medications(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE invoices (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_number VARCHAR(50) NOT NULL UNIQUE,
  patient_id INT UNSIGNED NOT NULL,
  appointment_id INT UNSIGNED,
  issue_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  status ENUM('unpaid','paid','partially_paid','cancelled') DEFAULT 'unpaid',
  CONSTRAINT fk_invoices_patient FOREIGN KEY (patient_id)
    REFERENCES patients(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_invoices_appointment FOREIGN KEY (appointment_id)
    REFERENCES appointments(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE invoice_line_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT UNSIGNED NOT NULL,
  description VARCHAR(255) NOT NULL,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  line_total AS (quantity * unit_price) STORED,
  CONSTRAINT fk_line_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoices(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE payments (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT UNSIGNED NOT NULL,
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  amount DECIMAL(12,2) NOT NULL,
  method ENUM('cash','card','mobile_money','insurance') DEFAULT 'cash',
  transaction_ref VARCHAR(255),
  CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id)
    REFERENCES invoices(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



CREATE TABLE users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(150),
  email VARCHAR(255) UNIQUE,
  role ENUM('admin','receptionist','doctor','nurse','pharmacist') DEFAULT 'receptionist',
  active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_invoices_patient ON invoices(patient_id);


INSERT INTO specialties (name, description) VALUES
  ('General Practice','General family medicine'),
  ('Pediatrics','Child health'),
  ('Dermatology','Skin specialist');

INSERT INTO doctors (first_name,last_name,email,phone,specialty_id) VALUES
  ('Brian','mwangi','brianmwanginjeri20@gmail.com','+254700111222',1),
  ('Mary','kamau','mary.kamau@gmail.com','+254700333444',2),
  ('James',"kimani",'james.kimani@gmail.com','+254700555666',3);

INSERT INTO patients (first_name,last_name,date_of_birth,national_id,email,phone,address) VALUES
  ('Alice','kimari','1990-05-12','ID123456','alicekimari@email.com','+254701000111','Nairobi, Kenya'),
  ('Michael','mwangi','1985-10-20','ID654321','michaelmwangi@email.com','+254701000222','Mombasa, Kenya'),
  ('Sophia','kangethe','2000-03-15','ID789012','sophiakangethe@email.com','+254701000333','Kisumu, Kenya');

INSERT INTO rooms (room_number,floor,type,notes) VALUES
  ('101','1','consultation','General consultation room'),
  ('202','2','treatment','Treatment room with equipment'),
  ('303','3','surgery','Surgical suite');

INSERT INTO services (code,name,price) VALUES
  ('CONSULT','Consultation',20.00),
  ('XRAY_CHST','Chest X-Ray',50.00),
  ('BLOOD_CBC','Complete Blood Count',30.00);



