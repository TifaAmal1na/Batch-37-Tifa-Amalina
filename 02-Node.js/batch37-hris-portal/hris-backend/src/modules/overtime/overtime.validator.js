
// src/modules/overtime/overtime.validator.js
const { z } = require("zod");

// Employee ID
const employeeId = z.coerce.number().int().positive();

// Overtime Date
const overtimeDate = z.iso
  .date({
    error: "overtime_date harus menggunakan format YYYY-MM-DD",
  })
  .refine(
    (value) => value >= new Date().toLocaleDateString("en-CA", {
      timeZone: "Asia/Jakarta",
    }),
    "Tanggal overtime tidak boleh sebelum hari ini",
  );

// Hours: NUMERIC(4, 2), maksimal 99.99
const hours = z.coerce
  .number()
  .positive("hours harus lebih dari 0")
  .max(4, "Jam lembur maksimal 4 jam")
  .refine(
    (value) => Number.isFinite(value) && Number(value.toFixed(2)) === value,
    "hours maksimal memiliki 2 angka desimal",
  );

// Reason
const reason = z
  .string()
  .trim()
  .max(255, "reason maksimal 255 karakter")
  .nullable()
  .optional();

// Status
const status = z
  .enum(["Pending", "Approved", "Rejected"])
  .default("Pending");

// Approved By
const approvedBy = z
  .union([z.coerce.number().int().positive(), z.null()])
  .optional();

// Parameter ID
const overtimeIdParam = z.object({
  id: z.coerce.number().int().positive(),
});

// Query pagination
const listOvertimesQuery = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(10),
  search: z.string().trim().optional(),
  sortBy: z
    .enum([
      "overtime_id",
      "employee_id",
      "overtime_date",
      "hours",
      "status",
      "approved_by",
      "createdAt",
    ])
    .default("overtime_id"),
  order: z.enum(["asc", "desc"]).default("asc"),
});

// POST
const createOvertimeSchema = z.strictObject({
  employee_id: employeeId,
  overtime_date: overtimeDate,
  hours: hours,
  reason: reason,
  status: status,
  approved_by: approvedBy,
});

// PATCH
const updateOvertimeSchema = z
  .strictObject({
    employee_id: employeeId,
    overtime_date: overtimeDate,
    hours: hours,
    reason: reason,
    status: status,
    approved_by: approvedBy,
  })
  .partial();

module.exports = {
  overtimeIdParam,
  listOvertimesQuery,
  createOvertimeSchema,
  updateOvertimeSchema,
};
