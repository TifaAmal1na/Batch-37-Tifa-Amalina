const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('PayrollTransferDetail', {
    transfer_detail_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    transfer_batch_id: {
      type: DataTypes.UUID,
      allowNull: false,
      references: {
        model: 'payroll_transfer_batches',
        key: 'transfer_batch_id'
      },
      unique: "uq_ptd_batch_payroll"
    },
    payroll_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'payroll_history',
        key: 'payroll_id'
      },
      unique: "uq_ptd_batch_payroll"
    },
    employee_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'employees',
        key: 'employee_id'
      }
    },
    dest_bank_code: {
      type: DataTypes.STRING(10),
      allowNull: false
    },
    dest_account_no: {
      type: DataTypes.STRING(34),
      allowNull: false
    },
    dest_account_name: {
      type: DataTypes.STRING(150),
      allowNull: true
    },
    amount: {
      type: DataTypes.DECIMAL,
      allowNull: false
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "PENDING"
    },
    response_code: {
      type: DataTypes.STRING(20),
      allowNull: true
    },
    response_message: {
      type: DataTypes.STRING(255),
      allowNull: true
    },
    bank_transaction_ref: {
      type: DataTypes.STRING(100),
      allowNull: true
    },
    processed_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'payroll_transfer_details',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "idx_ptd_batch",
        fields: [
          { name: "transfer_batch_id" },
        ]
      },
      {
        name: "idx_ptd_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
      {
        name: "idx_ptd_payroll",
        fields: [
          { name: "payroll_id" },
        ]
      },
      {
        name: "idx_ptd_status",
        fields: [
          { name: "transfer_batch_id" },
          { name: "status" },
        ]
      },
      {
        name: "payroll_transfer_details_pkey",
        unique: true,
        fields: [
          { name: "transfer_detail_id" },
        ]
      },
      {
        name: "uq_ptd_batch_payroll",
        unique: true,
        fields: [
          { name: "transfer_batch_id" },
          { name: "payroll_id" },
        ]
      },
    ]
  });
};
