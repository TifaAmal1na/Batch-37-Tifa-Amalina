const { z } = require("zod");

const tripIdParam = z.object({
  id: z.coerce.number().int().positive(),
});

const employeeId = z.coerce.number().int().positive();

const destination = z
  .string()
  .trim()
  .min(1, "Destination wajib diisi")
  .max(100, "Destination maksimal 100 karakter");

const tripDate = z.iso.date({
  error: "Format tanggal harus YYYY-MM-DD",
});

const purpose = z
  .string()
  .trim()
  .max(255, "Purpose maksimal 255 karakter")
  .nullable()
  .optional();

const totalBudget = z
  .union([
    z.coerce
      .number()
      .nonnegative("Total budget tidak boleh negatif")
      .max(999999999999.99, "Total budget terlalu besar")
      .refine(
        (value) => Number.isFinite(value) && Number(value.toFixed(2)) === value,
        "Total budget maksimal 2 angka desimal",
      ),
    z.null(),
  ])
  .optional();

const status = z.enum(["Planned", "Ongoing", "Completed"]);

// Schema utama
const businessTripSchema = z.strictObject({
  employee_id: employeeId,
  destination,
  start_date: tripDate,
  end_date: tripDate,
  purpose,
  total_budget: totalBudget,
  status: status.default("Planned"),
});

// POST
const createBusinessTripSchema = businessTripSchema.refine(
  (data) => data.end_date >= data.start_date,
  {
    message: "End date tidak boleh sebelum start date",
    path: ["end_date"],
  },
);

// PATCH
const updateBusinessTripSchema = businessTripSchema
  .omit({ employee_id: true })
  .partial()
  .refine((data) => Object.keys(data).length > 0, {
    message: "Minimal satu field harus diisi",
  })
  .refine(
    (data) => {
      if (!data.start_date || !data.end_date) return true;
      return data.end_date >= data.start_date;
    },
    {
      message: "End date tidak boleh sebelum start date",
      path: ["end_date"],
    },
  );

const listBusinessTripsQuery = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(10),
  search: z.string().trim().optional(),
  sortBy: z
    .enum([
      "trip_id",
      "destination",
      "start_date",
      "end_date",
      "total_budget",
      "status",
      "createdAt",
    ])
    .default("trip_id"),
  order: z.enum(["asc", "desc", "ASC", "DESC"]).default("desc"),
});

module.exports = {
  tripIdParam,
  createBusinessTripSchema,
  updateBusinessTripSchema,
  listBusinessTripsQuery,
};
