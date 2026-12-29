// src/modules/department/business_trip.repository.js
const { Op } = require("sequelize");
const { BusinessTrip, Employee } = require("../../database/models");

const BusinessTripRepository = {
  findAll({ page, limit, search, sortBy, order }) {
    const where = {};

    if (search) {
      where[Op.or] = [
        { destination: { [Op.iLike]: `%${search}%` } },
        { purpose: { [Op.iLike]: `%${search}%` } },
        { status: { [Op.iLike]: `%${search}%` } },
      ];
    }

    return BusinessTrip.findAndCountAll({
      where,
      attributes: {
        exclude: ["createdAt", "employee_id"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      distinct: true,
    });
  },

  findById: (tripId) =>
    BusinessTrip.findByPk(tripId, {
      attributes: {
        exclude: ["createdAt", "updatedAt"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
    }),

  findByEmployeeId: (employeeId) =>
    BusinessTrip.findAll({
      where: { employee_id: employeeId },
      attributes: {
        exclude: ["createdAt", "employee_id"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
    }),

  findOverlappingTrip: (
    employeeId,
    startDate,
    endDate,
    excludeTripId = null,
  ) => {
    const where = {
      employee_id: employeeId,
      start_date: {
        [Op.lte]: endDate,
      },
      end_date: {
        [Op.gte]: startDate,
      },
    };

    if (excludeTripId !== null) {
      where.trip_id = {
        [Op.ne]: excludeTripId,
      };
    }

    return BusinessTrip.findOne({ where });
  },

  async create(data) {
    const businessTrip = await BusinessTrip.create(data);
    return businessTrip.get({ plain: true });
  },

  async update(tripId, data) {
    await BusinessTrip.update(data, {
      where: { trip_id: tripId },
    });
  },

  async remove(tripId) {
    return BusinessTrip.destroy({
      where: { trip_id: tripId },
    });
  },
};

module.exports = BusinessTripRepository;
