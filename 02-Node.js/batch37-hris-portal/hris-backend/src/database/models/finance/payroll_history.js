const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('PayrollHistory', {
    payroll_id: {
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
      unique: "uq_payroll_period"
    },
    run_id: {
      type: DataTypes.UUID,
      allowNull: true,
      comment: "FK ke payroll_runs — tahu slip ini bagian dari run mana",
      references: {
        model: 'payroll_runs',
        key: 'run_id'
      }
    },
    period_month: {
      type: DataTypes.SMALLINT,
      allowNull: false,
      unique: "uq_payroll_period"
    },
    period_year: {
      type: DataTypes.INTEGER,
      allowNull: false,
      unique: "uq_payroll_period"
    },
    base_salary: {
      type: DataTypes.DECIMAL,
      allowNull: false
    },
    total_allowance: {
      type: DataTypes.DECIMAL,
      allowNull: true,
      defaultValue: 0
    },
    total_deduction: {
      type: DataTypes.DECIMAL,
      allowNull: true,
      defaultValue: 0
    },
    net_salary: {
      type: DataTypes.DECIMAL,
      allowNull: false
    },
    payment_date: {
      type: DataTypes.DATEONLY,
      allowNull: true
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: true,
      defaultValue: "Draft"
    }
  }, {
    sequelize,
    tableName: 'payroll_history',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "idx_payroll_history_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
      {
        name: "idx_payroll_history_run",
        fields: [
          { name: "run_id" },
        ]
      },
      {
        name: "payroll_history_pkey",
        unique: true,
        fields: [
          { name: "payroll_id" },
        ]
      },
      {
        name: "uq_payroll_period",
        unique: true,
        fields: [
          { name: "employee_id" },
          { name: "period_month" },
          { name: "period_year" },
        ]
      },
    ]
  });
};
