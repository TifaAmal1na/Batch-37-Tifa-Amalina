// src/modules/employee/overtime.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createOvertimeService = (overtimeRepository, employeeRepository) => {
  const findOrFail = async (overtimeId) => {
    const overtime = await overtimeRepository.findById(overtimeId);

    if (!overtime) {
      throw new AppError("Overtime tidak ditemukan", 404);
    }

    return overtime;
  };

  const validateEmployee = async (employeeId) => {
    const employee = await employeeRepository.findById(employeeId);

    if (!employee) {
      throw new AppError("Employee tidak ditemukan", 404);
    }
  };

  const validateApprover = async (approvedBy) => {
    if (approvedBy == null) return;

    const approver = await employeeRepository.findById(approvedBy);

    if (!approver) {
      throw new AppError("Employee approver tidak ditemukan", 404);
    }
  };

  const validateDuplicateOvertime = async (
    employeeId,
    overtimeDate,
    excludeOvertimeId = null,
  ) => {
    const existingOvertime = await overtimeRepository.findByEmployeeAndDate(
      employeeId,
      overtimeDate,
    );

    if (
      existingOvertime &&
      Number(existingOvertime.overtime_id) !== Number(excludeOvertimeId)
    ) {
      throw new AppError(
        "Employee sudah memiliki pengajuan overtime pada tanggal tersebut",
        409,
      );
    }
  };

  return {
    async getOvertimes(query) {
      const { rows, count } = await overtimeRepository.findAll(query);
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

    async getOvertimeById(overtimeId) {
      return findOrFail(overtimeId);
    },

    async createOvertime(data) {
      // Pastikan employee terdaftar
      await validateEmployee(data.employee_id);

      // Pastikan approver terdaftar jika diisi
      await validateApprover(data.approved_by);

      await validateDuplicateOvertime(data.employee_id, data.overtime_date);

      // Simpan overtime
      return overtimeRepository.create(data);
    },

    async updateOvertime(overtimeId, data) {
      const currentOvertime = await findOrFail(overtimeId);

      const effectiveEmployeeId =
        data.employee_id ?? currentOvertime.employee_id;

      const effectiveOvertimeDate =
        data.overtime_date ?? currentOvertime.overtime_date;

      await validateEmployee(effectiveEmployeeId);

      const employeeChanged =
        Number(effectiveEmployeeId) !== Number(currentOvertime.employee_id);

      const dateChanged =
        effectiveOvertimeDate !== currentOvertime.overtime_date;

      // Cek duplikasi hanya jika employee atau tanggal berubah
      if (employeeChanged || dateChanged) {
        await validateDuplicateOvertime(
          effectiveEmployeeId,
          effectiveOvertimeDate,
          overtimeId,
        );
      }

      const effectiveApproverId =
        data.approved_by !== undefined
          ? data.approved_by
          : currentOvertime.approved_by;

      await validateApprover(effectiveApproverId);

      await overtimeRepository.update(overtimeId, data);

      return findOrFail(overtimeId);
    },

    async deleteOvertime(overtimeId) {
  const overtime = await findOrFail(overtimeId);

  if (overtime.status === "Approved") {
    throw new AppError(
      "Overtime yang sudah disetujui tidak dapat dihapus",
      409
    );
  }

  await overtimeRepository.remove(overtimeId);
},
  };
};

module.exports = createOvertimeService;
