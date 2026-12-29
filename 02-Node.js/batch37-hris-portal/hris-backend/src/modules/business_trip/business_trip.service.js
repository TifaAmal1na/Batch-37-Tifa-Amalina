// src/modules/department/department.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createBusinessTripService = (
  businessTripRepository,
  employeeRepository,
) => {
  const findOrFail = async (tripId) => {
    const businessTrip = await businessTripRepository.findById(tripId);

    if (!businessTrip) {
      throw new AppError("Business trip tidak ditemukan", 404);
    }

    return businessTrip;
  };

  const validateEmployee = async (employeeId) => {
    const employee = await employeeRepository.findById(employeeId);

    if (!employee) {
      throw new AppError("Employee tidak ditemukan", 404);
    }
  };

  const validateTripDates = (startDate, endDate) => {
    if (endDate < startDate) {
      throw new AppError("End date tidak boleh sebelum start date", 400);
    }
  };

  const validateOverlappingTrip = async (
    employeeId,
    startDate,
    endDate,
    excludeTripId = null,
  ) => {
    const existingTrip = await businessTripRepository.findOverlappingTrip(
      employeeId,
      startDate,
      endDate,
      excludeTripId,
    );

    if (existingTrip) {
      throw new AppError(
        "Employee sudah memiliki Business Trip pada rentang tanggal tersebut",
        409,
      );
    }
  };

  return {
    async getBusinessTrips(query) {
      const { rows, count } = await businessTripRepository.findAll(query);

      const { page, limit } = query;
      const totalPages = Math.ceil(count / limit);

      return {
        data: rows,
        pagination: {
          page,
          limit,
          total: count,
          totalPages,
          hasNext: page < totalPages,
          hasPrev: page > 1,
        },
      };
    },

    async getBusinessTripById(tripId) {
      return findOrFail(tripId);
    },

    async createBusinessTrip(data) {
      await validateEmployee(data.employee_id);

      validateTripDates(data.start_date, data.end_date);

      await validateOverlappingTrip(
        data.employee_id,
        data.start_date,
        data.end_date,
      );

      return businessTripRepository.create(data);
    },

    async updateBusinessTrip(tripId, data) {
      const currentTrip = await findOrFail(tripId);

      const effectiveEmployeeId = data.employee_id ?? currentTrip.employee_id;

      const effectiveStartDate = data.start_date ?? currentTrip.start_date;

      const effectiveEndDate = data.end_date ?? currentTrip.end_date;

      await validateEmployee(effectiveEmployeeId);

      validateTripDates(effectiveStartDate, effectiveEndDate);

      // Cek apakah employee atau rentang tanggal berubah
      const employeeChanged =
        data.employee_id !== undefined &&
        Number(data.employee_id) !== Number(currentTrip.employee_id);

      const startDateChanged =
        data.start_date !== undefined &&
        data.start_date !== currentTrip.start_date;

      const endDateChanged =
        data.end_date !== undefined && data.end_date !== currentTrip.end_date;

      // Validasi overlap hanya jika employee atau tanggal berubah
      if (employeeChanged || startDateChanged || endDateChanged) {
        await validateOverlappingTrip(
          effectiveEmployeeId,
          effectiveStartDate,
          effectiveEndDate,
          tripId,
        );
      }

      await businessTripRepository.update(tripId, data);

      return findOrFail(tripId);
    },

    async deleteBusinessTrip(tripId) {
      await findOrFail(tripId);

      await businessTripRepository.remove(tripId);
    },
  };
};

module.exports = createBusinessTripService;
