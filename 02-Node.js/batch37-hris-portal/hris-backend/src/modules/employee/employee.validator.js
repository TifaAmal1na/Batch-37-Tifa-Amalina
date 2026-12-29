// src/modules/employee/employee.validator.js
const { z } = require("zod");

// First Name: nullable, maksimal 20 karakter
const firstName = z
  .string({
    error: "first_name harus berupa teks",
  })
  .trim()
  .max(20, "first_name maksimal 20 karakter")
  .nullable()
  .optional();

// Last Name: wajib, maksimal 25 karakter
const lastName = z
  .string({
    error: (iss) =>
      iss.input === undefined
        ? "last_name wajib diisi"
        : "last_name harus berupa teks",
  })
  .trim()
  .min(1, "last_name tidak boleh kosong")
  .max(25, "last_name maksimal 25 karakter");

// Email
const email = z
  .string()
  .trim()
  .email("Format email tidak valid")
  .max(100, "email maksimal 100 karakter");

// Phone Number
const phoneNumber = z
  .string()
  .trim()
  .max(20, "phone_number maksimal 20 karakter")
  .nullable()
  .optional();

// Date
const hireDate = z.iso.date({
  error: "hire_date harus menggunakan format YYYY-MM-DD",
});

// Job ID
const jobId = z.coerce
  .number()
  .int()
  .positive("job_id harus berupa angka positif");

// Salary
const salary = z.coerce
  .number()
  .positive("salary harus lebih dari 0")
  .max(999999.99, "salary maksimal 999999.99")
  .refine(
    (value) => Number.isFinite(value) && Number(value.toFixed(2)) === value,
    "salary maksimal memiliki 2 angka desimal",
  );

// Manager ID
const managerId = z
  .union([z.coerce.number().int().positive(), z.null()])
  .optional();

// Department ID
const departmentId = z
  .union([z.coerce.number().int().positive(), z.null()])
  .optional();

// Employment Status
const employmentStatus = z
  .enum(["ACTIVE", "ON_LEAVE", "SUSPENDED", "RESIGNED", "TERMINATED"])
  .default("ACTIVE");

// Employment Type
const employmentType = z
  .enum(["PERMANENT", "CONTRACT", "INTERN", "PROBATION"])
  .default("PERMANENT");

// Termination Date
const terminationDate = z.iso
  .date({
    error: "termination_date harus menggunakan format YYYY-MM-DD",
  })
  .nullable()
  .optional();

const employeeIdParam = z.object({
  id: z.coerce.number().int().positive(),
});

const listEmployeesQuery = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(10),
  search: z.string().trim().optional(),
  sortBy: z
    .enum([
      "employee_id",
      "first_name",
      "last_name",
      "email",
      "phone_number",
      "hire_date",
      "job_id",
      "salary",
      "manager_id",
      "department_id",
      "employment_status",
      "employment_type",
      "termination_date",
    ])
    .default("employee_id"),
  order: z.enum(["asc", "desc"]).default("asc"),
});

// 1. POST
const employeeSchema = z.strictObject({
  first_name: firstName,
  last_name: lastName,
  email: email,
  phone_number: phoneNumber,
  hire_date: hireDate,
  job_id: jobId,
  salary: salary,
  manager_id: managerId,
  department_id: departmentId,
  employment_status: employmentStatus,
  employment_type: employmentType,
  termination_date: terminationDate,
});

// 2. POST: termination_date tidak boleh sebelum hire_date
const createEmployeeSchema = employeeSchema.refine(
  (data) => {
    if (!data.termination_date) return true;

    return data.termination_date >= data.hire_date;
  },
  {
    message: "termination_date tidak boleh sebelum hire_date",
    path: ["termination_date"],
  },
);

// const updateEmployeeSchema = z.strictObject({
//   first_name: firstName,
//   last_name: lastName,
//   email: email,
//   phone_number: phoneNumber,
//   hire_date: hireDate,
//   job_id: jobId,
//   salary: salary,
//   manager_id: managerId,
//   department_id: departmentId,
//   employment_status: employmentStatus,
//   employment_type: employmentType,
//   termination_date: terminationDate,
// });

// PATCH: semua field boleh tidak dikirim
const updateEmployeeSchema = employeeSchema.partial().refine(
  (data) => {
    // Validasi jika kedua tanggal dikirim
    if (!data.hire_date || !data.termination_date) return true;

    return data.termination_date >= data.hire_date;
  },
  {
    message: "termination_date tidak boleh sebelum hire_date",
    path: ["termination_date"],
  },
);

module.exports = {
  employeeIdParam,
  listEmployeesQuery,
  createEmployeeSchema,
  updateEmployeeSchema,
};
