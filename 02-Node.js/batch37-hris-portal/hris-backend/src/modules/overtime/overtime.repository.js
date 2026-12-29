// src/modules/overtime/overtime.repository.js
const { Op } = require("sequelize");
const { Overtime, Employee } = require("../../database/models");

const OvertimeRepository = {
  findAll({ page, limit, search, sortBy, order }) {
    const where = {};

    if (search) {
      where[Op.or] = [
        { overtime_date: { [Op.iLike]: `%${search}%` } },
        { reason: { [Op.iLike]: `%${search}%` } },
        { status: { [Op.iLike]: `%${search}%` } },
        { approved_by: { [Op.iLike]: `%${search}%` } },
      ];
    }

    return Overtime.findAndCountAll({
      where,
      attributes: {
        exclude: ["createdAt", "updatedAt", "employee_id"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
        {
          model: Employee,
          as: "approver",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      distinct: true,
    });
  },

  findById: (overtimeId) =>
    Overtime.findByPk(overtimeId, {
      attributes: {
        exclude: ["createdAt", "updatedAt"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
        {
          model: Employee,
          as: "approver",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
    }),

  findByEmployeeId: (employeeId) =>
    Overtime.findAll({
      where: { employee_id: employeeId },
      attributes: {
        exclude: ["updatedAt", "employee_id", "createdAt"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
        {
          model: Employee,
          as: "approver",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
    }),

  findByEmployeeAndDate: (
    employeeId,
    overtimeDate,
    excludeOvertimeId = null,
  ) => {
    const where = {
      employee_id: employeeId,
      overtime_date: overtimeDate,
    };

    if (excludeOvertimeId !== null) {
      where.overtime_id = {
        [Op.ne]: excludeOvertimeId,
      };
    }

    return Overtime.findOne({ where });
  },

  async create(data) {
    const overtime = await Overtime.create(data);
    return overtime.get({ plain: true });
  },

  async update(overtimeId, data) {
    await Overtime.update(data, {
      where: { overtime_id: overtimeId },
    });
  },

  async remove(overtimeId) {
    await Overtime.destroy({
      where: { overtime_id: overtimeId },
    });
  },
};

module.exports = OvertimeRepository;
