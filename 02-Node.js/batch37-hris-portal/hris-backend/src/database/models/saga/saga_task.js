const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('SagaTask', {
    task_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    saga_id: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'saga_instances',
        key: 'saga_id'
      },
      unique: "uq_saga_task_name"
    },
    task_name: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: "uq_saga_task_name"
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "PENDING"
    },
    assigned_to_emp_id: {
      type: DataTypes.INTEGER,
      allowNull: true,
      references: {
        model: 'employees',
        key: 'employee_id'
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
    due_date: {
      type: DataTypes.DATE,
      allowNull: true
    },
    input_payload: {
      type: DataTypes.JSONB,
      allowNull: true
    },
    output_payload: {
      type: DataTypes.JSONB,
      allowNull: true
    },
    error_message: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    retry_count: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0
    },
    last_attempt_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'saga_tasks',
    schema: 'saga',
    timestamps: true,
    indexes: [
      {
        name: "idx_saga_tasks_assignee",
        fields: [
          { name: "assigned_to_emp_id" },
        ]
      },
      {
        name: "idx_saga_tasks_saga",
        fields: [
          { name: "saga_id" },
        ]
      },
      {
        name: "saga_tasks_pkey",
        unique: true,
        fields: [
          { name: "task_id" },
        ]
      },
      {
        name: "uq_saga_task_name",
        unique: true,
        fields: [
          { name: "saga_id" },
          { name: "task_name" },
        ]
      },
    ]
  });
};
