// src/modules/employee/employee.repository.js
const { Op } = require("sequelize");
const { Employee, Job, Department } = require("../../database/models");

const EmployeeRepository = {
  findAll({ page, limit, search, sortBy, order }) {
    const where = {};
    if (search) {
      where[Op.or] = [
        { first_name: { [Op.iLike]: `%${search}%` } },
        { last_name: { [Op.iLike]: `%${search}%` } },
        { email: { [Op.iLike]: `%${search}%` } },
      ];
    }

    return Employee.findAndCountAll({
      where,
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      raw: true,
    });
  },

  findById: (employeeId) => Employee.findByPk(employeeId, { raw: true }),

  findByEmail(email) {
    return Employee.findOne({
      where: { email },
      raw: true,
    });
  },

  findJobById(jobId) {
    return Job.findByPk(jobId, { raw: true });
  },

  findDepartmentById(departmentId) {
    return Department.findByPk(departmentId, { raw: true });
  },

  findManagerById(managerId) {
    return Employee.findByPk(managerId, { raw: true });
  },

  async create(data) {
    const employee = await Employee.create(data);
    return employee.get({ plain: true });
  },

  async update(employeeId, data) {
    await Employee.update(data, { where: { employee_id: employeeId } });
  },

  async remove(employeeId) {
    await Employee.destroy({ where: { employee_id: employeeId } });
  },

  findByIdWithRelations(employeeId) {
    return Employee.findByPk(employeeId, {
      include: [
        {
          model: Job,
          as: "job",
          attributes: ["job_id", "job_title", "min_salary", "max_salary"],
        },
        {
          model: Department,
          as: "department",
          attributes: ["department_id", "department_name", "location_id"],
        },
      ],
    });
  },
};

module.exports = EmployeeRepository;
