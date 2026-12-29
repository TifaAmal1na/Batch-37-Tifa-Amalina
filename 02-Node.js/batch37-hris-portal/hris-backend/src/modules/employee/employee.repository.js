// src/modules/employee/employee.repository.js
const { Op } = require("sequelize");
const {
  Employee,
  Job,
  Department,
  Dependent,
  EmployeeBankAccount,
} = require("../../database/models");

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
      attributes: {
        exclude: [
          "createdAt",
          "updatedAt",
          "job_id",
          "department_id",
          "manager_id",
        ],
      },
      include: [
        {
          model: Job,
          as: "job",
          attributes: ["job_id", "job_title"],
        },
        {
          model: Department,
          as: "department",
          attributes: ["department_id", "department_name"],
        },
        {
          model: Employee,
          as: "manager",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      distinct: true,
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

  async hasDependencies(employeeId) {
    const [managerCount, dependentCount, bankAccountCount] = await Promise.all([
      Employee.count({
        where: { manager_id: employeeId },
      }),

      Dependent.count({
        where: { employee_id: employeeId },
      }),

      EmployeeBankAccount.count({
        where: { employee_id: employeeId },
      }),
    ]);

    return {
      isUsedAsManager: managerCount > 0,
      hasDependents: dependentCount > 0,
      hasBankAccounts: bankAccountCount > 0,
    };
  },

  findByIdWithRelations(employeeId) {
    return Employee.findByPk(employeeId, {
      attributes: {
        exclude: [
          "createdAt",
          "updatedAt",
          "job_id",
          "department_id",
          "manager_id",
        ],
      },
      include: [
        {
          model: Job,
          as: "job",
          attributes: ["job_id", "job_title"],
        },
        {
          model: Department,
          as: "department",
          attributes: ["department_id", "department_name"],
        },
        {
          model: Employee,
          as: "manager",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
    });
  },
};

module.exports = EmployeeRepository;
