// src/modules/department/department.validator.js
const { z } = require("zod");

const departmentName = z
  .string({
    error: (iss) =>
      iss.input === undefined
        ? "department_name wajib diisi"
        : "department_name harus berupa teks",
  })
  .trim()
  .min(1, "department_name tidak boleh kosong")
  .max(30, "department_name maksimal 30 karakter");

const departmentIdParam = z.object({
  id: z.coerce.number().int().positive(),
});

const listDepartmentsQuery = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(10),
  search: z.string().trim().optional(),
  sortBy: z
    .enum(["department_id", "department_name"])
    .default("department_id"),
  order: z.enum(["asc", "desc"]).default("asc"),
});

const locationId = z.coerce.number().int().positive({
  message: "location_id harus berupa angka positif",
});

const createDepartmentSchema = z.strictObject({
  department_name: departmentName,
  location_id: locationId,
});

// PUT UPDATE SEMUA DATA
// const updateDepartmentSchema = z.strictObject({
//   department_name: departmentName,
//   location_id: locationId,
// });

// PATCH DATA YANG DIMAU AJA, TAPI JIKA METHOD TETAP PUT DENGAN PENERAPAPAN INI GAADA BEDANYA
const updateDepartmentSchema = createDepartmentSchema.partial();

module.exports = {
  departmentIdParam,
  listDepartmentsQuery,
  createDepartmentSchema,
  updateDepartmentSchema,
};
