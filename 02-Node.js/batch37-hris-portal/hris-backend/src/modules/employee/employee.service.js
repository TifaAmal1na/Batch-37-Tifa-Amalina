// src/modules/employee/employee.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createEmployeeService = (employeeRepository) => {
  const findOrFail = async (employeeId) => {
    const employee = await employeeRepository.findById(employeeId);
    if (!employee) throw new AppError("Employee tidak ditemukan", 404);
    return employee;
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

      // 4. Cek manager jika diisi
      if (data.manager_id != null) {
        const manager = await employeeRepository.findManagerById(
          data.manager_id,
        );

        if (!manager) {
          throw new AppError("Manager tidak ditemukan", 404);
        }
      }

      // 5. Simpan employee
      return employeeRepository.create(data);
    },

    async updateEmployee(employeeId, data) {
      await findOrFail(employeeId);
      await employeeRepository.update(employeeId, data);
      return findOrFail(employeeId);
    },

    async deleteEmployee(employeeId) {
      await findOrFail(employeeId);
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
