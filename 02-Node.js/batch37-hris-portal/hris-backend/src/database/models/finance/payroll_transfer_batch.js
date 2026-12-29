const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('PayrollTransferBatch', {
    transfer_batch_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    run_id: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'payroll_runs',
        key: 'run_id'
      }
    },
    saga_id: {
      type: DataTypes.UUID,
      allowNull: true,
      references: {
        model: 'saga_instances',
        key: 'saga_id'
      }
    },
    external_ref_no: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: "uq_ptb_ext_ref"
    },
    bank_batch_id: {
      type: DataTypes.UUID,
      allowNull: true
    },
    source_account_no: {
      type: DataTypes.STRING(34),
      allowNull: false
    },
    file_checksum: {
      type: DataTypes.STRING(128),
      allowNull: true
    },
    total_records: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0
    },
    total_amount: {
      type: DataTypes.DECIMAL,
      allowNull: false,
      defaultValue: 0
    },
    success_records: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0
    },
    failed_records: {
      type: DataTypes.INTEGER,
      allowNull: false,
      defaultValue: 0
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "CREATED"
    },
    failure_reason: {
      type: DataTypes.TEXT,
      allowNull: true
    },
    sent_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    last_status_check_at: {
      type: DataTypes.DATE,
      allowNull: true
    },
    completed_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'payroll_transfer_batches',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "idx_ptb_bank_batch_id",
        fields: [
          { name: "bank_batch_id" },
        ]
      },
      {
        name: "idx_ptb_run",
        fields: [
          { name: "run_id" },
        ]
      },
      {
        name: "idx_ptb_saga",
        fields: [
          { name: "saga_id" },
        ]
      },
      {
        name: "idx_ptb_status",
        fields: [
          { name: "status" },
        ]
      },
      {
        name: "payroll_transfer_batches_pkey",
        unique: true,
        fields: [
          { name: "transfer_batch_id" },
        ]
      },
      {
        name: "uq_ptb_ext_ref",
        unique: true,
        fields: [
          { name: "external_ref_no" },
        ]
      },
    ]
  });
};
