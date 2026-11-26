
# HR-Core & Payroll Management System

Database design untuk sistem Enterprise Management, Human Resource (HR), dan Payroll menggunakan PostgreSQL. Sistem menerapkan konsep relational database dan Role-Based Access Control (RBAC) untuk mengatur hak akses pengguna. Sistem menggunakan local authentication dengan password hashing dan menyediakan fitur manajemen enterprise, user, role, permission, department, employee, serta payroll.

## Section 1. Entity Relationship Diagram (ERD)

![HR-Core Database ERD](docs/image.png)

ERD ini menggambarkan relasi antar 10 tabel dalam database HR-Core:

- `enterprises` — Menyimpan informasi perusahaan.
- `users` — Menyimpan akun pengguna dan autentikasi lokal.
- `roles` — Menyimpan role pengguna pada setiap enterprise.
- `permissions` — Menyimpan daftar permission sistem.
- `user_roles` — Menghubungkan pengguna dengan role.
- `role_permissions` — Menghubungkan role dengan permission.
- `departments` — Menyimpan departemen perusahaan.
- `employees` — Menyimpan data karyawan dan hubungan manager.
- `payroll_periods` — Menyimpan periode payroll.
- `payroll_milestones` — Menyimpan tugas dan progres proses payroll.

## Section 2. DDL (Data Definition Language)

DDL digunakan untuk membuat struktur database, tabel, primary key, foreign key, constraint, dan index.

Database menggunakan PostgreSQL dengan extension `pgcrypto` untuk pembuatan UUID dan hashing password menggunakan bcrypt.

```sql
-- ============================================================
-- HR-CORE DATABASE
-- PostgreSQL | 10 Tables | Local Authentication
-- ============================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

BEGIN;

-- 1. ENTERPRISES
CREATE TABLE enterprises (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. USERS
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    enterprise_id UUID NOT NULL
        REFERENCES enterprises(id) ON DELETE CASCADE,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    phone_number VARCHAR(30),
    avatar_url TEXT,
    account_status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (account_status IN (
            'PENDING', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED'
        )),
    email_verified_at TIMESTAMPTZ,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (enterprise_id, id)
);

-- 3. ROLES
CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    enterprise_id UUID NOT NULL
        REFERENCES enterprises(id) ON DELETE CASCADE,
    role_name VARCHAR(100) NOT NULL,
    role_code VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (enterprise_id, role_code),
    UNIQUE (enterprise_id, id)
);

-- 4. PERMISSIONS
CREATE TABLE permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    permission_name VARCHAR(150) NOT NULL,
    permission_code VARCHAR(150) NOT NULL UNIQUE,
    module_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. USER_ROLES
CREATE TABLE user_roles (
    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID NOT NULL
        REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    assigned_by UUID
        REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (user_id, role_id)
);

-- 6. ROLE_PERMISSIONS
CREATE TABLE role_permissions (
    role_id UUID NOT NULL
        REFERENCES roles(id) ON DELETE CASCADE,
    permission_id UUID NOT NULL
        REFERENCES permissions(id) ON DELETE CASCADE,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (role_id, permission_id)
);

-- 7. DEPARTMENTS
CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    enterprise_id UUID NOT NULL
        REFERENCES enterprises(id) ON DELETE CASCADE,
    department_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (enterprise_id, department_name),
    UNIQUE (enterprise_id, id)
);

-- 8. EMPLOYEES
CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    enterprise_id UUID NOT NULL
        REFERENCES enterprises(id) ON DELETE CASCADE,
    user_id UUID UNIQUE
        REFERENCES users(id) ON DELETE SET NULL,
    department_id UUID NOT NULL
        REFERENCES departments(id),
    manager_id UUID
        REFERENCES employees(id) ON DELETE SET NULL,
    employee_name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(30),
    job_role VARCHAR(100),
    hire_date DATE,
    salary NUMERIC(15,2),
    status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE'
        CHECK (status IN (
            'ACTIVE', 'INACTIVE', 'ON_LEAVE', 'TERMINATED'
        )),
    CHECK (salary IS NULL OR salary >= 0),
    CHECK (manager_id IS NULL OR manager_id <> id)
);

-- 9. PAYROLL_PERIODS
CREATE TABLE payroll_periods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    enterprise_id UUID NOT NULL
        REFERENCES enterprises(id) ON DELETE CASCADE,
    period_code VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    payment_date DATE,
    total_employees INTEGER NOT NULL DEFAULT 0
        CHECK (total_employees >= 0),
    total_amount NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (total_amount >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN (
            'PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'
        )),
    CHECK (start_date <= end_date),
    UNIQUE (enterprise_id, period_code),
    UNIQUE (enterprise_id, id)
);

-- 10. PAYROLL_MILESTONES
CREATE TABLE payroll_milestones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payroll_period_id UUID NOT NULL
        REFERENCES payroll_periods(id) ON DELETE CASCADE,
    task_name VARCHAR(150) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN (
            'PENDING', 'IN_PROGRESS', 'COMPLETED', 'FAILED'
        )),
    progress NUMERIC(5,2) NOT NULL DEFAULT 0
        CHECK (progress >= 0 AND progress <= 100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (payroll_period_id, task_name)
);

-- INDEXES
CREATE INDEX idx_users_enterprise
    ON users(enterprise_id);

CREATE INDEX idx_roles_enterprise
    ON roles(enterprise_id);

CREATE INDEX idx_user_roles_role
    ON user_roles(role_id);

CREATE INDEX idx_role_permissions_permission
    ON role_permissions(permission_id);

CREATE INDEX idx_departments_enterprise
    ON departments(enterprise_id);

CREATE INDEX idx_employees_enterprise
    ON employees(enterprise_id);

CREATE INDEX idx_employees_department
    ON employees(department_id);

CREATE INDEX idx_employees_manager
    ON employees(manager_id);

CREATE INDEX idx_payroll_enterprise
    ON payroll_periods(enterprise_id);

CREATE INDEX idx_milestones_period
    ON payroll_milestones(payroll_period_id);

COMMIT;
```

## Section 3. DML (Data Manipulation Language)

DML digunakan untuk memasukkan dan mengambil data dari database. Sample data berikut mencakup enterprise, users, roles, permissions, departments, employees, dan payroll.

### 3.1 Insert Enterprise

```sql
INSERT INTO enterprises (
    id,
    company_name,
    email
)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'HR-Core Enterprise',
    'admin@hrcore.com'
);
```

### 3.2 Insert Users

Password demo menggunakan hashing bcrypt melalui extension `pgcrypto`.

```sql
INSERT INTO users (
    id,
    enterprise_id,
    full_name,
    email,
    password_hash,
    phone_number,
    account_status,
    email_verified_at
)
VALUES
(
    '22222222-2222-2222-2222-222222222221',
    '11111111-1111-1111-1111-111111111111',
    'John Admin',
    'admin@hrcore.com',
    crypt('DemoPass123!', gen_salt('bf')),
    '+1555000111',
    'ACTIVE',
    NOW()
),
(
    '22222222-2222-2222-2222-222222222222',
    '11111111-1111-1111-1111-111111111111',
    'Sarah HR',
    'sarah@hrcore.com',
    crypt('DemoPass123!', gen_salt('bf')),
    '+1555000222',
    'ACTIVE',
    NOW()
),
(
    '22222222-2222-2222-2222-222222222223',
    '11111111-1111-1111-1111-111111111111',
    'David Payroll',
    'david@hrcore.com',
    crypt('DemoPass123!', gen_salt('bf')),
    '+1555000333',
    'ACTIVE',
    NOW()
);
```

### 3.3 Insert Roles

```sql
INSERT INTO roles (
    id,
    enterprise_id,
    role_name,
    role_code,
    description
)
VALUES
(
    '33333333-3333-3333-3333-333333333331',
    '11111111-1111-1111-1111-111111111111',
    'Enterprise Admin',
    'ENTERPRISE_ADMIN',
    'Full enterprise administration'
),
(
    '33333333-3333-3333-3333-333333333332',
    '11111111-1111-1111-1111-111111111111',
    'HR Admin',
    'HR_ADMIN',
    'Manage employee information'
),
(
    '33333333-3333-3333-3333-333333333333',
    '11111111-1111-1111-1111-111111111111',
    'Payroll Admin',
    'PAYROLL_ADMIN',
    'Manage payroll processes'
);
```

### 3.4 Insert Permissions

```sql
INSERT INTO permissions (
    id,
    permission_name,
    permission_code,
    module_name,
    description
)
VALUES
(
    '44444444-4444-4444-4444-444444444441',
    'View Employees',
    'employee.view',
    'Employee',
    'View employee directory'
),
(
    '44444444-4444-4444-4444-444444444442',
    'Create Employee',
    'employee.create',
    'Employee',
    'Create employee records'
),
(
    '44444444-4444-4444-4444-444444444443',
    'Update Employee',
    'employee.update',
    'Employee',
    'Update employee records'
),
(
    '44444444-4444-4444-4444-444444444444',
    'View Payroll',
    'payroll.view',
    'Payroll',
    'View payroll periods'
),
(
    '44444444-4444-4444-4444-444444444445',
    'Process Payroll',
    'payroll.process',
    'Payroll',
    'Process payroll tasks'
),
(
    '44444444-4444-4444-4444-444444444446',
    'Update Milestone',
    'milestone.update',
    'Payroll',
    'Update payroll milestone progress'
);
```

### 3.5 Insert User Roles

```sql
INSERT INTO user_roles (
    user_id,
    role_id,
    assigned_by
)
VALUES
(
    '22222222-2222-2222-2222-222222222221',
    '33333333-3333-3333-3333-333333333331',
    NULL
),
(
    '22222222-2222-2222-2222-222222222222',
    '33333333-3333-3333-3333-333333333332',
    '22222222-2222-2222-2222-222222222221'
),
(
    '22222222-2222-2222-2222-222222222223',
    '33333333-3333-3333-3333-333333333333',
    '22222222-2222-2222-2222-222222222221'
);
```

### 3.6 Insert Role Permissions

```sql
INSERT INTO role_permissions (
    role_id,
    permission_id
)
VALUES
-- Enterprise Admin
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444441'),
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444442'),
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444443'),
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444444'),
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444445'),
('33333333-3333-3333-3333-333333333331',
 '44444444-4444-4444-4444-444444444446'),

-- HR Admin
('33333333-3333-3333-3333-333333333332',
 '44444444-4444-4444-4444-444444444441'),
('33333333-3333-3333-3333-333333333332',
 '44444444-4444-4444-4444-444444444442'),
('33333333-3333-3333-3333-333333333332',
 '44444444-4444-4444-4444-444444444443'),

-- Payroll Admin
('33333333-3333-3333-3333-333333333333',
 '44444444-4444-4444-4444-444444444444'),
('33333333-3333-3333-3333-333333333333',
 '44444444-4444-4444-4444-444444444445'),
('33333333-3333-3333-3333-333333333333',
 '44444444-4444-4444-4444-444444444446');
```

### 3.7 Insert Departments

```sql
INSERT INTO departments (
    id,
    enterprise_id,
    department_name
)
VALUES
(
    '55555555-5555-5555-5555-555555555551',
    '11111111-1111-1111-1111-111111111111',
    'Engineering'
),
(
    '55555555-5555-5555-5555-555555555552',
    '11111111-1111-1111-1111-111111111111',
    'Sales'
),
(
    '55555555-5555-5555-5555-555555555553',
    '11111111-1111-1111-1111-111111111111',
    'Marketing'
),
(
    '55555555-5555-5555-5555-555555555554',
    '11111111-1111-1111-1111-111111111111',
    'Operations'
),
(
    '55555555-5555-5555-5555-555555555555',
    '11111111-1111-1111-1111-111111111111',
    'Human Resources'
);
```

### 3.8 Insert Employees

The complete SQL setup script generates exactly 20 employee records using `generate_series(1, 20)`. Each department receives four employees, with sample salaries, hire dates, job roles, and manager relationships.

```sql
SELECT
    d.department_name,
    COUNT(e.id) AS total_employees
FROM departments d
LEFT JOIN employees e
    ON e.department_id = d.id
WHERE d.enterprise_id =
    '11111111-1111-1111-1111-111111111111'
GROUP BY d.id, d.department_name
ORDER BY d.department_name;
```

### 3.9 Insert Payroll Periods

```sql
INSERT INTO payroll_periods (
    id,
    enterprise_id,
    period_code,
    start_date,
    end_date,
    payment_date,
    total_employees,
    total_amount,
    status
)
VALUES
(
    '77777777-7777-7777-7777-777777777771',
    '11111111-1111-1111-1111-111111111111',
    'PAY-2026-05',
    '2026-05-01',
    '2026-05-31',
    '2026-05-28',
    20,
    2005000,
    'IN_PROGRESS'
),
(
    '77777777-7777-7777-7777-777777777772',
    '11111111-1111-1111-1111-111111111111',
    'PAY-2026-04',
    '2026-04-01',
    '2026-04-30',
    '2026-04-28',
    20,
    2005000,
    'COMPLETED'
),
(
    '77777777-7777-7777-7777-777777777773',
    '11111111-1111-1111-1111-111111111111',
    'PAY-2026-03',
    '2026-03-01',
    '2026-03-31',
    '2026-03-28',
    20,
    2005000,
    'COMPLETED'
);
```

### 3.10 Insert Payroll Milestones

```sql
INSERT INTO payroll_milestones (
    id,
    payroll_period_id,
    task_name,
    status,
    progress
)
VALUES
(
    '88888888-8888-8888-8888-888888888881',
    '77777777-7777-7777-7777-777777777771',
    'Run Payroll',
    'COMPLETED',
    100
),
(
    '88888888-8888-8888-8888-888888888882',
    '77777777-7777-7777-7777-777777777771',
    'Calculate Absensi',
    'COMPLETED',
    100
),
(
    '88888888-8888-8888-8888-888888888883',
    '77777777-7777-7777-7777-777777777771',
    'Calculate Business Trip',
    'COMPLETED',
    100
),
(
    '88888888-8888-8888-8888-888888888884',
    '77777777-7777-7777-7777-777777777771',
    'Calculate Overtime',
    'IN_PROGRESS',
    80
),
(
    '88888888-8888-8888-8888-888888888885',
    '77777777-7777-7777-7777-777777777771',
    'Calculate Health Insurance',
    'PENDING',
    0
),
(
    '88888888-8888-8888-8888-888888888886',
    '77777777-7777-7777-7777-777777777771',
    'Generate Payroll Employee',
    'PENDING',
    0
),
(
    '88888888-8888-8888-8888-888888888887',
    '77777777-7777-7777-7777-777777777771',
    'Wiring to Bank',
    'PENDING',
    0
),
(
    '88888888-8888-8888-8888-888888888888',
    '77777777-7777-7777-7777-777777777771',
    'Send Notification to Employee',
    'PENDING',
    0
);
```

### 3.11 Test Queries

#### A. Employee List

```sql
SELECT
    e.id,
    e.employee_name,
    e.email,
    e.phone,
    d.department_name,
    e.job_role,
    e.hire_date,
    e.salary,
    m.employee_name AS manager
FROM employees e
JOIN departments d
    ON d.id = e.department_id
LEFT JOIN employees m
    ON m.id = e.manager_id
WHERE e.enterprise_id =
    '11111111-1111-1111-1111-111111111111'
ORDER BY e.employee_name;
```

#### B. Payroll Hub

```sql
SELECT
    period_code,
    start_date,
    end_date,
    payment_date,
    total_employees,
    total_amount,
    status
FROM payroll_periods
WHERE enterprise_id =
    '11111111-1111-1111-1111-111111111111'
ORDER BY start_date DESC;
```

#### C. Payroll Milestones

```sql
SELECT
    pp.period_code,
    pp.start_date,
    pp.end_date,
    pm.task_name,
    pm.status,
    pm.progress
FROM payroll_periods pp
JOIN payroll_milestones pm
    ON pm.payroll_period_id = pp.id
WHERE pp.id =
    '77777777-7777-7777-7777-777777777771'
AND pp.enterprise_id =
    '11111111-1111-1111-1111-111111111111'
ORDER BY pm.created_at, pm.task_name;
```

#### D. Users, Roles, and Permissions

```sql
SELECT
    u.full_name,
    u.email,
    r.role_name,
    p.module_name,
    p.permission_code
FROM users u
JOIN user_roles ur
    ON ur.user_id = u.id
JOIN roles r
    ON r.id = ur.role_id
JOIN role_permissions rp
    ON rp.role_id = r.id
JOIN permissions p
    ON p.id = rp.permission_id
ORDER BY
    u.full_name,
    r.role_name,
    p.permission_code;
```

#### E. Payroll Milestone Progress Summary

```sql
SELECT
    pp.period_code,
    COUNT(pm.id) AS total_tasks,
    COUNT(pm.id) FILTER (
        WHERE pm.status = 'COMPLETED'
    ) AS completed_tasks,
    COUNT(pm.id) FILTER (
        WHERE pm.status = 'IN_PROGRESS'
    ) AS running_tasks,
    COUNT(pm.id) FILTER (
        WHERE pm.status = 'PENDING'
    ) AS pending_tasks,
    COALESCE(ROUND(AVG(pm.progress), 2), 0)
        AS average_progress
FROM payroll_periods pp
LEFT JOIN payroll_milestones pm
    ON pm.payroll_period_id = pp.id
WHERE pp.id =
    '77777777-7777-7777-7777-777777777771'
GROUP BY pp.id, pp.period_code;
```

#### F. Verify Local Password

```sql
SELECT
    email,
    crypt('DemoPass123!', password_hash) = password_hash
        AS password_is_valid
FROM users
WHERE email = 'admin@hrcore.com';
```

#### G. Total Employees

```sql
SELECT
    COUNT(*) AS total_employees
FROM employees
WHERE enterprise_id =
    '11111111-1111-1111-1111-111111111111';
```

## How to Run

1. Install PostgreSQL and ensure the database server is running.
2. Create the target database if it does not exist.
3. Connect to the target database using `psql`, pgAdmin, or another PostgreSQL client.
4. Execute the complete SQL setup script, including the DDL and sample DML.
5. Run the test queries to verify the database structure and sample records.

Example:

```bash
psql -U postgres -d hr_core_db -f hr_core.sql
```

Replace `hr_core.sql` with the actual filename of your SQL script.

## Conclusion

HR-Core provides a relational database foundation for enterprise management, local authentication, role-based access control, employee management, and payroll tracking. Primary keys, foreign keys, constraints, and indexes help maintain data integrity and support the core HR and payroll workflows.
