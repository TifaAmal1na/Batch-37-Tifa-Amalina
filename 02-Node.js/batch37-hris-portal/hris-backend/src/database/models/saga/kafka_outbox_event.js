const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('KafkaOutboxEvent', {
    event_id: {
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
      }
    },
    task_id: {
      type: DataTypes.UUID,
      allowNull: true,
      references: {
        model: 'saga_tasks',
        key: 'task_id'
      },
      unique: "uq_outbox_task_event"
    },
    aggregate_type: {
      type: DataTypes.STRING(50),
      allowNull: false,
      defaultValue: "PAYROLL"
    },
    event_type: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: "uq_outbox_task_event"
    },
    payload: {
      type: DataTypes.JSONB,
      allowNull: false
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "PENDING"
    },
    processed_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'kafka_outbox_events',
    schema: 'saga',
    timestamps: true,
    indexes: [
      {
        name: "idx_payroll_outbox_pending",
        fields: [
          { name: "status" },
          { name: "created_at" },
        ]
      },
      {
        name: "kafka_outbox_events_pkey",
        unique: true,
        fields: [
          { name: "event_id" },
        ]
      },
      {
        name: "uq_outbox_task_event",
        unique: true,
        fields: [
          { name: "task_id" },
          { name: "event_type" },
        ]
      },
    ]
  });
};
