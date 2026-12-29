const { z } = require("zod");

const attendanceStatuses = ["Present", "Sick", "Leave", "Alpha"];

const attendanceIdParam = z.object({
  id: z.coerce.number().int().positive(),
});

const listAttendancesQuery = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(10),
  employee_id: z.coerce.number().int().positive().optional(),
  date: z.iso.date().optional(),
  start_date: z.iso.date().optional(),
  end_date: z.iso.date().optional(),
  search: z.string().trim().optional(),
  sortBy: z
    .enum(["attendance_id", "attendance_date", "status"])
    .default("attendance_date"),
  order: z.enum(["asc", "desc"]).default("desc"),
});

const createAttendanceSchema = z
  .object({
    attendance_date: z.iso.date(),
    check_in: z.coerce.date().nullable().optional(),
    check_out: z.coerce.date().nullable().optional(),
    status: z.enum(attendanceStatuses).default("Present"),
    notes: z.string().max(255).nullable().optional(),
    employee_id: z.coerce.number().int().positive(),
  })
  .strict();

const updateAttendanceSchema = z
  .object({
    attendance_date: z.iso.date().optional(),
    check_in: z.coerce.date().nullable().optional(),
    check_out: z.coerce.date().nullable().optional(),
    status: z.enum(attendanceStatuses).optional(),
    notes: z.string().max(255).nullable().optional(),
  })
  .strict();

module.exports = {
  attendanceIdParam,
  listAttendancesQuery,
  createAttendanceSchema,
  updateAttendanceSchema,
};
