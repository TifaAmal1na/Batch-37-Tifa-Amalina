// src/modules/employee/attendances.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createAttendanceService = (attendanceRepository, employeeRepository) => {
  const findOrFail = async (attendanceId) => {
    const attendance = await attendanceRepository.findById(attendanceId);

    if (!attendance) {
      throw new AppError("Attendance tidak ditemukan", 404);
    }

    return attendance;
  };

  const validateEmployee = async (employeeId) => {
    const employee = await employeeRepository.findById(employeeId);

    if (!employee) {
      throw new AppError("Employee tidak ditemukan", 404);
    }
  };

  const validateStatus = (status) => {
    const allowedStatuses = ["Present", "Sick", "Leave", "Alpha"];

    if (status !== undefined && !allowedStatuses.includes(status)) {
      throw new AppError("Status attendance tidak valid", 400);
    }
  };

  // Validasi tanggal attendance
  const validateAttendanceDate = (attendanceDate) => {
    const today = new Intl.DateTimeFormat("en-CA", {
      timeZone: "Asia/Jakarta",
    }).format(new Date());

    if (attendanceDate < today) {
      throw new AppError(
        "Attendance tidak dapat dibuat untuk tanggal yang sudah lewat",
        400,
      );
    }
  };

  const validateCheckTime = (checkIn, checkOut) => {
    if (checkIn && checkOut && new Date(checkOut) < new Date(checkIn)) {
      throw new AppError("Check out tidak boleh sebelum check in", 400);
    }
  };

  const validateDuplicateAttendance = async (
    employeeId,
    attendanceDate,
    excludeId = null,
  ) => {
    const existing = await attendanceRepository.findByEmployeeAndDate(
      employeeId,
      attendanceDate,
      excludeId,
    );

    if (existing) {
      throw new AppError(
        "Employee sudah memiliki attendance pada tanggal tersebut",
        409,
      );
    }
  };

  const getTodayJakarta = () => {
    return new Intl.DateTimeFormat("en-CA", {
      timeZone: "Asia/Jakarta",
    }).format(new Date());
  };

  const normalizeAttendanceDate = (date) => {
    if (date instanceof Date) {
      return new Intl.DateTimeFormat("en-CA", {
        timeZone: "Asia/Jakarta",
      }).format(date);
    }

    return String(date).slice(0, 10);
  };

  return {
    async getAttendances(query) {
      const { rows, count } = await attendanceRepository.findAll(query);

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

    async getAttendanceById(attendanceId) {
      return findOrFail(attendanceId);
    },

    async createAttendance(data) {
      await validateEmployee(data.employee_id);

      validateAttendanceDate(data.attendance_date);
      validateStatus(data.status);

      const attendanceData = {
        ...data,
        status: data.status || "Present",
      };

      if (attendanceData.status !== "Present") {
        attendanceData.check_in = null;
        attendanceData.check_out = null;
      }

      validateCheckTime(attendanceData.check_in, attendanceData.check_out);

      await validateDuplicateAttendance(
        attendanceData.employee_id,
        attendanceData.attendance_date,
      );

      return attendanceRepository.create(attendanceData);
    },
    async updateAttendance(attendanceId, data, employeeId = null) {
      const currentAttendance = await findOrFail(attendanceId);
      if (!currentAttendance.employee_id) {
        throw new AppError("Employee ID tidak ditemukan pada attendance", 500);
      }

      // Validasi kepemilikan jika employeeId diberikan.
      if (
        employeeId !== null &&
        Number(currentAttendance.employee_id) !== Number(employeeId)
      ) {
        throw new AppError("Anda tidak memiliki akses ke attendance ini", 403);
      }

      // Validasi status.
      validateStatus(data.status);

      const effectiveStatus = data.status ?? currentAttendance.status;

      const effectiveCheckIn =
        data.check_in !== undefined
          ? data.check_in
          : currentAttendance.check_in;

      const effectiveCheckOut =
        data.check_out !== undefined
          ? data.check_out
          : currentAttendance.check_out;

      const effectiveDate =
        data.attendance_date ?? currentAttendance.attendance_date;

      // Status selain Present tidak boleh memiliki waktu absensi.
      if (effectiveStatus !== "Present") {
        data.check_in = null;
        data.check_out = null;
      } else {
        // Present wajib memiliki check-in.
        if (!effectiveCheckIn) {
          throw new AppError("Check in wajib diisi untuk status Present", 400);
        }

        // Check-out tidak boleh lebih awal dari check-in.
        validateCheckTime(effectiveCheckIn, effectiveCheckOut);
      }

      // Cek duplikasi jika tanggal diubah.
      const dateChanged =
        data.attendance_date !== undefined &&
        normalizeAttendanceDate(data.attendance_date) !==
          normalizeAttendanceDate(currentAttendance.attendance_date);

      if (dateChanged) {
        await validateDuplicateAttendance(
          currentAttendance.employee_id,
          effectiveDate,
          attendanceId,
        );
      }

      await attendanceRepository.update(attendanceId, data);

      return findOrFail(attendanceId);
    },
    async deleteAttendance(attendanceId) {
      const attendance = await findOrFail(attendanceId);

      const today = getTodayJakarta();
      const attendanceDate = normalizeAttendanceDate(
        attendance.attendance_date,
      );

      if (attendanceDate < today) {
        throw new AppError(
          "Attendance tanggal lampau tidak dapat dihapus",
          400,
        );
      }

      await attendanceRepository.remove(attendanceId);
    },
  };
};

module.exports = createAttendanceService;
