const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('EmployeeBankAccount', {
    account_id: {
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
    bank_code: {
      type: DataTypes.STRING(10),
      allowNull: false
    },
    bank_name: {
      type: DataTypes.STRING(100),
      allowNull: true
    },
    account_no: {
      type: DataTypes.STRING(34),
      allowNull: false
    },
    account_name: {
      type: DataTypes.STRING(150),
      allowNull: false
    },
    is_primary: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: true
    },
    is_active: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: true
    },
    verified_at: {
      type: DataTypes.DATE,
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'employee_bank_accounts',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "employee_bank_accounts_pkey",
        unique: true,
        fields: [
          { name: "account_id" },
        ]
      },
      {
        name: "idx_eba_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
      {
        name: "uq_employee_primary_account",
        unique: true,
        fields: [
          { name: "employee_id" },
        ]
      },
    ]
  });
};
