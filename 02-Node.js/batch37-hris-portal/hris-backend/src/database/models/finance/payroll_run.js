const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('PayrollRun', {
    run_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    run_code: {
      type: DataTypes.STRING(30),
      allowNull: false,
      unique: "uq_payroll_run_code"
    },
    period_month: {
      type: DataTypes.SMALLINT,
      allowNull: false,
      unique: "uq_payroll_run_period"
    },
    period_year: {
      type: DataTypes.INTEGER,
      allowNull: false,
      unique: "uq_payroll_run_period"
    },
    description: {
      type: DataTypes.STRING(255),
      allowNull: true
    },
    department_id: {
      type: DataTypes.INTEGER,
      allowNull: true,
      comment: "NULL = generate semua department sekaligus",
      references: {
        model: 'departments',
        key: 'department_id'
      },
      unique: "uq_payroll_run_period"
    },
    run_type: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "REGULAR",
      comment: "REGULAR=bulanan, THR=hari raya, BONUS=tahunan, CORRECTION=koreksi",
      unique: "uq_payroll_run_period"
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "DRAFT"
    },
    total_employees: {
      type: DataTypes.INTEGER,
      allowNull: true,
      defaultValue: 0
    },
    total_gross: {
      type: DataTypes.DECIMAL,
      allowNull: true,
      defaultValue: 0
    },
    total_deduction: {
      type: DataTypes.DECIMAL,
      allowNull: true,
      defaultValue: 0
    },
    total_net: {
      type: DataTypes.DECIMAL,
      allowNull: true,
      defaultValue: 0
    },
    total_paid: {
      type: DataTypes.INTEGER,
      allowNull: true,
      defaultValue: 0
    },
    saga_id: {
      type: DataTypes.UUID,
      allowNull: true,
      comment: "Link ke saga_instances untuk tracking workflow generate payroll",
      references: {
        model: 'saga_instances',
        key: 'saga_id'
      }
    },
    started_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    completed_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    approved_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    paid_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    generated_by: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'employees',
        key: 'employee_id'
      }
    },
    approved_by: {
      type: DataTypes.INTEGER,
      allowNull: true,
      references: {
        model: 'employees',
        key: 'employee_id'
      }
    },
    cancelled_by: {
      type: DataTypes.INTEGER,
      allowNull: true
    },
    cancel_reason: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    notes: {
      type: DataTypes.TEXT,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'payroll_runs',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "idx_payroll_runs_dept",
        fields: [
          { name: "department_id" },
        ]
      },
      {
        name: "idx_payroll_runs_period",
        fields: [
          { name: "period_year" },
          { name: "period_month" },
        ]
      },
      {
        name: "idx_payroll_runs_saga",
        fields: [
          { name: "saga_id" },
        ]
      },
      {
        name: "idx_payroll_runs_status",
        fields: [
          { name: "status" },
        ]
      },
      {
        name: "pk_payroll_runs",
        unique: true,
        fields: [
          { name: "run_id" },
        ]
      },
      {
        name: "uq_payroll_run_code",
        unique: true,
        fields: [
          { name: "run_code" },
        ]
      },
      {
        name: "uq_payroll_run_period",
        unique: true,
        fields: [
          { name: "period_month" },
          { name: "period_year" },
          { name: "run_type" },
          { name: "department_id" },
        ]
      },
    ]
  });
};
