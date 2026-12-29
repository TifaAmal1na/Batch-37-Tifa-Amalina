// src/modules/department/department.repository.js
const { Op } = require("sequelize");
const { Department, Location } = require("../../database/models");

const DepartmentRepository = {
  findAll({ page, limit, search, sortBy, order }) {
    const where = {};
    if (search) where.department_name = { [Op.iLike]: `%${search}%` };

    return Department.findAndCountAll({
      where,
      // attributes: {
      //   exclude: ["location_id"],
      // },
      include: [
        {
          model: Location,
          as: "location",
          attributes: [
            "location_id",
            "street_address",
            // "postal_code",
            // "city",
            // "state_province",
            // "country_id",
          ],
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

  findByIdWithLocation: (departmentId) =>
    Department.findByPk(departmentId, {
      include: [
        {
          model: Location,
          as: "location",
          attributes: [
            "location_id",
            "street_address",
            // "postal_code",
            // "city",
            // "state_province",
            // "country_id",
          ],
        },
      ],
    }),
};

module.exports = DepartmentRepository;
