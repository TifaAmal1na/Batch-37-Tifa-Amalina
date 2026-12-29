const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('SagaTaskAttempt', {
    attempt_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    task_id: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'saga_tasks',
        key: 'task_id'
      },
      unique: "uq_sta_task_attempt"
    },
    attempt_no: {
      type: DataTypes.INTEGER,
      allowNull: false,
      unique: "uq_sta_task_attempt"
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false
    },
    request_payload: {
      type: DataTypes.JSONB,
      allowNull: true
    },
    response_payload: {
      type: DataTypes.JSONB,
      allowNull: true
    },
    http_status: {
      type: DataTypes.INTEGER,
      allowNull: true
    },
    error_message: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    started_at: {
      type: DataTypes.DATE,
      allowNull: false
    },
    finished_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'saga_task_attempts',
    schema: 'saga',
    timestamps: true,
    indexes: [
      {
        name: "idx_sta_task",
        fields: [
          { name: "task_id" },
        ]
      },
      {
        name: "saga_task_attempts_pkey",
        unique: true,
        fields: [
          { name: "attempt_id" },
        ]
      },
      {
        name: "uq_sta_task_attempt",
        unique: true,
        fields: [
          { name: "task_id" },
          { name: "attempt_no" },
        ]
      },
    ]
  });
};
