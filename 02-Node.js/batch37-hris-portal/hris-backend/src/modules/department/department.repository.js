// src/modules/department/department.repository.js
const { Op } = require("sequelize");
const { Department, Location, Employee } = require("../../database/models");

const DepartmentRepository = {
  findAll({ page, limit, search, sortBy, order }) {
    const where = {};
    if (search) where.department_name = { [Op.iLike]: `%${search}%` };

    return Department.findAndCountAll({
      where,
      attributes: {
        exclude: ["location_id"],
      },
      include: [
        {
          model: Location,
          as: "location",
          attributes: ["location_id", "street_address"],
        },
      ],
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      distinct: true,
    });
  },

  findById: (departmentId) => Department.findByPk(departmentId, { raw: true }),

  async create(data) {
    const department = await Department.create(data);
    return department.get({ plain: true });
  },

  async update(departmentId, data) {
    await Department.update(data, { where: { department_id: departmentId } });
  },

  async remove(departmentId) {
    await Department.destroy({ where: { department_id: departmentId } });
  },

  async hasDependencies(departmentId) {
    const employeeCount = await Employee.count({
      where: {
        department_id: departmentId,
      },
    });

    return employeeCount > 0;
  },

  findByIdWithLocation: (departmentId) =>
    Department.findByPk(departmentId, {
      attributes: {
        exclude: ["location_id"],
      },
      include: [
        {
          model: Location,
          as: "location",
          attributes: ["location_id", "street_address"],
        },
      ],
    }),

  async findByName(departmentName, excludeId = null) {
    const where = {
      department_name: {
        [Op.iLike]: departmentName.trim(),
      },
    };

    if (excludeId !== null) {
      where.department_id = {
        [Op.ne]: excludeId,
      };
    }

    return Department.findOne({ where, raw: true });
  },
};

module.exports = DepartmentRepository;
