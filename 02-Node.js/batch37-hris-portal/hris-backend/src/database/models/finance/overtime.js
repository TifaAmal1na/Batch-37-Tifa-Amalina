const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('Overtime', {
    overtime_id: {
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
      }
    },
    overtime_date: {
      type: DataTypes.DATEONLY,
      allowNull: false
    },
    hours: {
      type: DataTypes.DECIMAL,
      allowNull: false
    },
    reason: {
      type: DataTypes.STRING(255),
      allowNull: true
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: true,
      defaultValue: "Pending"
    },
    approved_by: {
      type: DataTypes.INTEGER,
      allowNull: true,
      references: {
        model: 'employees',
        key: 'employee_id'
      }
    }
  }, {
    sequelize,
    tableName: 'overtime',
    schema: 'fin',
    timestamps: true,
    indexes: [
      {
        name: "idx_overtime_approver",
        fields: [
          { name: "approved_by" },
        ]
      },
      {
        name: "idx_overtime_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
      {
        name: "overtime_pkey",
        unique: true,
        fields: [
          { name: "overtime_id" },
        ]
      },
    ]
  });
};
