// src/modules/department/department.service.js
const AppError = require("../../shared/utils/AppError");

// Factory + Dependency Injection
const createDepartmentService = (departmentRepository) => {
  const findOrFail = async (departmentId) => {
    const department = await departmentRepository.findById(departmentId);
    if (!department) throw new AppError("Department tidak ditemukan", 404);
    return department;
  };

  return {
    async getDepartments(query) {
      const { rows, count } = await departmentRepository.findAll(query);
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

    //getDepartmentById: findOrFail,

    async createDepartment(data) {
      const existingDepartment = await departmentRepository.findByName(
        data.department_name,
      );

      if (existingDepartment) {
        throw new AppError("Department name sudah ada", 409);
      }

      return departmentRepository.create(data);
    },

    async updateDepartment(departmentId, data) {
      await findOrFail(departmentId);

      if (data.department_name !== undefined) {
        const existingDepartment = await departmentRepository.findByName(
          data.department_name,
          departmentId,
        );

        if (existingDepartment) {
          throw new AppError("Department name sudah ada", 409);
        }
      }

      await departmentRepository.update(departmentId, data);

      return getDepartmentById(departmentId);
    },

    async deleteDepartment(departmentId) {
      await findOrFail(departmentId);

      const hasDependencies =
        await departmentRepository.hasDependencies(departmentId);

      if (hasDependencies) {
        throw new AppError(
          "Department tidak dapat dihapus karena masih digunakan oleh Employee",
          409,
        );
      }

      await departmentRepository.remove(departmentId);
    },

    async hasDependencies(departmentId) {
      const employeeCount = await Employee.count({
        where: { department_id: departmentId },
      });

      return employeeCount > 0;
    },

    async getDepartmentById(departmentId) {
      const department =
        await departmentRepository.findByIdWithLocation(departmentId);
      if (!department) throw new AppError("Department tidak ditemukan", 404);
      return department;
    },
  };
};

module.exports = createDepartmentService;
