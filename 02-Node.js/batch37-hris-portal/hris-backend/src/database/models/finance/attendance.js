const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('Attendance', {
    attendance_id: {
      autoIncrement: true,
      type: DataTypes.INTEGER,
      allowNull: false,
      primaryKey: true
    },
    employee_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'employees',
        key: 'employee_id'
      },
      unique: "uq_emp_date"
    },
    attendance_date: {
      type: DataTypes.DATEONLY,
      allowNull: false,
      unique: "uq_emp_date"
    },
    check_in: {
      type: DataTypes.DATE,
      allowNull: true
    },
    check_out: {
      type: DataTypes.DATE,
      allowNull: true
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: true
    },
    notes: {
      type: DataTypes.STRING(255),
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'attendances',
    schema: 'fin',
    timestamps: true,
    indexes: [
      {
        name: "attendances_pkey",
        unique: true,
        fields: [
          { name: "attendance_id" },
        ]
      },
      {
        name: "idx_attendances_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
      {
        name: "uq_emp_date",
        unique: true,
        fields: [
          { name: "employee_id" },
          { name: "attendance_date" },
        ]
      },
    ]
  });
};
