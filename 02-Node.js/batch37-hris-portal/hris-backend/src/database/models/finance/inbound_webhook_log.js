const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('InboundWebhookLog', {
    webhook_log_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    transfer_batch_id: {
      type: DataTypes.UUID,
      allowNull: true,
      references: {
        model: 'payroll_transfer_batches',
        key: 'transfer_batch_id'
      }
    },
    external_event_id: {
      type: DataTypes.STRING(150),
      allowNull: false,
      unique: "uq_iwl_external_event"
    },
    event_type: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    payload: {
      type: DataTypes.JSONB,
      allowNull: false
    },
    signature_received: {
      type: DataTypes.STRING(255),
      allowNull: false
    },
    is_signature_valid: {
      type: DataTypes.BOOLEAN,
      allowNull: false
    },
    processing_status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "RECEIVED"
    },
    error_message: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    received_at: {
      type: DataTypes.DATE,
      allowNull: false,
      defaultValue: Sequelize.Sequelize.literal('CURRENT_TIMESTAMP')
    },
    processed_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'inbound_webhook_log',
    schema: 'fin',
    timestamps: false,
    indexes: [
      {
        name: "idx_iwl_batch",
        fields: [
          { name: "transfer_batch_id" },
        ]
      },
      {
        name: "idx_iwl_status",
        fields: [
          { name: "processing_status" },
        ]
      },
      {
        name: "inbound_webhook_log_pkey",
        unique: true,
        fields: [
          { name: "webhook_log_id" },
        ]
      },
      {
        name: "uq_iwl_external_event",
        unique: true,
        fields: [
          { name: "external_event_id" },
        ]
      },
    ]
  });
};
