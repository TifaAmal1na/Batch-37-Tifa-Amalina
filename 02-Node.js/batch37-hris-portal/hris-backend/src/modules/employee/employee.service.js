// src/modules/employee/employee.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createEmployeeService = (employeeRepository) => {
  const findOrFail = async (employeeId) => {
    const employee = await employeeRepository.findById(employeeId);

    if (!employee) {
      throw new AppError("Employee tidak ditemukan", 404);
    }

    return employee;
  };

  // Helper validasi tanggal
  const validateTerminationDate = ({ hireDate, terminationDate }) => {
    if (terminationDate != null && terminationDate < hireDate) {
      throw new AppError("termination_date tidak boleh sebelum hire_date", 400);
    }
  };

  // Validasi manager untuk create dan update
  const validateManager = async ({
    managerId,
    departmentId,
    employeeId = null,
  }) => {
    // Manager boleh NULL
    if (managerId == null) return;

    // Manager tidak boleh dirinya sendiri
    if (employeeId != null && Number(managerId) === Number(employeeId)) {
      throw new AppError(
        "Employee tidak boleh menjadi manager untuk dirinya sendiri",
        400,
      );
    }

    const manager = await employeeRepository.findManagerById(managerId);

    if (!manager) {
      throw new AppError("Manager tidak ditemukan", 404);
    }

    // Manager harus aktif
    if (manager.employment_status !== "ACTIVE") {
      throw new AppError("Manager harus berstatus ACTIVE", 400);
    }

    // Department harus sama jika keduanya memiliki department
    if (
      departmentId != null &&
      manager.department_id != null &&
      Number(departmentId) !== Number(manager.department_id)
    ) {
      throw new AppError(
        "Manager harus berasal dari department yang sama",
        400,
      );
    }
  };

  return {
    async getEmployees(query) {
      const { rows, count } = await employeeRepository.findAll(query);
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

    //getEmployeeById: findOrFail,

    async createEmployee(data) {
      // 1. Cek email duplikat
      const existingEmployee = await employeeRepository.findByEmail(data.email);

      if (existingEmployee) {
        throw new AppError("Email sudah digunakan", 409);
      }

      validateTerminationDate({
        hireDate: data.hire_date,
        terminationDate: data.termination_date,
      });

      // 2. Cek job
      const job = await employeeRepository.findJobById(data.job_id);

      if (!job) {
        throw new AppError("Job tidak ditemukan", 404);
      }

      // 3. Cek department jika diisi
      if (data.department_id != null) {
        const department = await employeeRepository.findDepartmentById(
          data.department_id,
        );

        if (!department) {
          throw new AppError("Department tidak ditemukan", 404);
        }
      }

      // 4. Validasi manager
      await validateManager({
        managerId: data.manager_id,
        departmentId: data.department_id,
      });
      // 5. Simpan employee
      return employeeRepository.create(data);
    },

    async updateEmployee(employeeId, data) {
      // 1. Ambil employee saat ini
      const currentEmployee = await findOrFail(employeeId);

      // Jika hire_date dikirim oleh client, gunakan nilai baru. Jika tidak dikirim, gunakan hire_date yang tersimpan di database.
      const effectiveHireDate =
        data.hire_date !== undefined
          ? data.hire_date
          : currentEmployee.hire_date;

      // Jika termination_date dikirim, gunakan nilai baru. Jika tidak dikirim, gunakan nilai yang tersimpan di database.
      const effectiveTerminationDate =
        data.termination_date !== undefined
          ? data.termination_date
          : currentEmployee.termination_date;

      validateTerminationDate({
        hireDate: effectiveHireDate,
        terminationDate: effectiveTerminationDate,
      });

      // 2. Validasi department jika diubah
      if (data.department_id != null) {
        const department = await employeeRepository.findDepartmentById(
          data.department_id,
        );

        if (!department) {
          throw new AppError("Department tidak ditemukan", 404);
        }
      }

      // 3. Tentukan manager dan department akhir
      const effectiveManagerId =
        data.manager_id !== undefined
          ? data.manager_id
          : currentEmployee.manager_id;

      const effectiveDepartmentId =
        data.department_id !== undefined
          ? data.department_id
          : currentEmployee.department_id;

      // 4. Validasi manager
      await validateManager({
        managerId: effectiveManagerId,
        departmentId: effectiveDepartmentId,
        employeeId,
      });

      // 5. Simpan perubahan
      await employeeRepository.update(employeeId, data);

      return findOrFail(employeeId);
    },

    async deleteEmployee(employeeId) {
      await findOrFail(employeeId);

      const dependencies = await employeeRepository.hasDependencies(employeeId);

      if (dependencies.isUsedAsManager) {
        throw new AppError(
          "Employee tidak dapat dihapus karena masih menjadi manager bagi employee lain",
          409,
        );
      }

      if (dependencies.hasDependents) {
        throw new AppError(
          "Employee tidak dapat dihapus karena masih memiliki data dependent",
          409,
        );
      }

      if (dependencies.hasBankAccounts) {
        throw new AppError(
          "Employee tidak dapat dihapus karena masih memiliki data rekening bank",
          409,
        );
      }

      await employeeRepository.remove(employeeId);
    },

    async getEmployeeById(employeeId) {
      const employee =
        await employeeRepository.findByIdWithRelations(employeeId);
      if (!employee) throw new AppError("Employee tidak ditemukan", 404);
      return employee;
    },
  };
};

module.exports = createEmployeeService;
