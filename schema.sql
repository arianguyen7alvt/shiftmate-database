-- =========================
-- CREATE DATABASE
-- =========================
CREATE DATABASE IF NOT EXISTS shiftmate;
USE shiftmate;

-- =========================
-- ROLES
-- =========================
CREATE TABLE roles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- =========================
-- USERS (LOGIN)
-- =========================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

-- =========================
-- EMPLOYEES
-- =========================
CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    hourly_rate DECIMAL(10,2) DEFAULT 0,
    max_shifts_per_week INT DEFAULT 5,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- =========================
-- AVAILABILITY (THỜI GIAN RẢNH)
-- =========================
CREATE TABLE availability (
    id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT NOT NULL,
    day_of_week ENUM('MON','TUE','WED','THU','FRI','SAT','SUN') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- =========================
-- SHIFTS (CA LÀM)
-- =========================
CREATE TABLE shifts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    shift_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    required_staff INT NOT NULL,
    status ENUM('OPEN','FILLED','CANCELLED') DEFAULT 'OPEN',
    created_by INT,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- =========================
-- SHIFT ASSIGNMENTS
-- =========================
CREATE TABLE shift_assignments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    shift_id INT NOT NULL,
    employee_id INT NOT NULL,
    assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('ASSIGNED','SWAP_REQUESTED','APPROVED','REJECTED') DEFAULT 'ASSIGNED',
    FOREIGN KEY (shift_id) REFERENCES shifts(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    UNIQUE (shift_id, employee_id)
);

-- =========================
-- SHIFT SWAP REQUESTS
-- =========================
CREATE TABLE shift_swap_requests (
    id INT PRIMARY KEY AUTO_INCREMENT,
    shift_assignment_id INT NOT NULL,
    requested_employee_id INT NOT NULL,
    target_employee_id INT NOT NULL,
    status ENUM('PENDING','APPROVED','REJECTED') DEFAULT 'PENDING',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (shift_assignment_id) REFERENCES shift_assignments(id),
    FOREIGN KEY (requested_employee_id) REFERENCES employees(id),
    FOREIGN KEY (target_employee_id) REFERENCES employees(id)
);

-- =========================
-- PAYROLL
-- =========================
CREATE TABLE payroll (
    id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT NOT NULL,
    week_start DATE NOT NULL,
    total_hours DECIMAL(5,2) DEFAULT 0,
    total_salary DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- =========================
-- NOTIFICATIONS
-- =========================
CREATE TABLE notifications (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    message TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
