// src/modules/attendances/attendances.repository.js

const { Op } = require("sequelize");
const { Attendance, Employee } = require("../../database/models");

const AttendanceRepository = {
  findAll({
    page,
    limit,
    search,
    sortBy,
    order,
    date,
    start_date,
    end_date,
    employee_id,
  }) {
    const where = {};

    if (employee_id) {
      where.employee_id = employee_id;
    }

    if (date) {
      where.attendance_date = date;
    } else if (start_date || end_date) {
      where.attendance_date = {};

      if (start_date) {
        where.attendance_date[Op.gte] = start_date;
      }

      if (end_date) {
        where.attendance_date[Op.lte] = end_date;
      }
      if (employee_id) {
        where.employee_id = employee_id;
      }
    }

    if (search) {
      where[Op.or] = [
        { status: { [Op.iLike]: `%${search}%` } },
        { notes: { [Op.iLike]: `%${search}%` } },
      ];
    }

    return Attendance.findAndCountAll({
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
      ],
      limit,
      offset: (page - 1) * limit,
      order: [[sortBy, order.toUpperCase()]],
      distinct: true,
    });
  },

  findById: (id) =>
    Attendance.findByPk(id, {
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

  findByEmployeeAndDate: (employeeId, attendanceDate, excludeId = null) => {
    const where = {
      employee_id: employeeId,
      attendance_date: attendanceDate,
    };

    if (excludeId !== null) {
      where.attendance_id = {
        [Op.ne]: excludeId,
      };
    }

    return Attendance.findOne({ where });
  },

  findByEmployeeId: (employeeId) =>
    Attendance.findAll({
      where: { employee_id: employeeId },
      attributes: {
        exclude: ["createdAt", "updatedAt", "employee_id"],
      },
      include: [
        {
          model: Employee,
          as: "employee",
          attributes: ["employee_id", "first_name", "last_name"],
        },
      ],
      order: [["attendance_date", "DESC"]],
    }),

  async create(data) {
    const attendance = await Attendance.create(data);
    return attendance.get({ plain: true });
  },

  async update(attendanceId, data) {
    await Attendance.update(data, {
      where: { attendance_id: attendanceId },
    });
  },

  async remove(attendanceId) {
    return Attendance.destroy({
      where: { attendance_id: attendanceId },
    });
  },

  async createAlphaForMissingEmployees(attendanceDate) {
    const employees = await Employee.findAll({
      where: {
        employment_status: "ACTIVE",
      },
      attributes: ["employee_id"],
      raw: true,
    });

    if (employees.length === 0) return;

    const records = employees.map((employee) => ({
      employee_id: employee.employee_id,
      attendance_date: attendanceDate,
      check_in: null,
      check_out: null,
      status: "Alpha",
      notes: "Otomatis Alpha karena tidak melakukan check-in",
    }));

    await Attendance.bulkCreate(records, {
      ignoreDuplicates: true,
    });
  },
};

module.exports = AttendanceRepository;
