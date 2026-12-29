const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('CompanyDisbursementAccount', {
    account_id: {
      autoIncrement: true,
      type: DataTypes.INTEGER,
      allowNull: false,
      primaryKey: true
    },
    department_id: {
      type: DataTypes.INTEGER,
      allowNull: true,
      references: {
        model: 'departments',
        key: 'department_id'
      }
    },
    bank_code: {
      type: DataTypes.STRING(10),
      allowNull: false
    },
    account_no: {
      type: DataTypes.STRING(34),
      allowNull: false
    },
    account_name: {
      type: DataTypes.STRING(150),
      allowNull: false
    },
    is_default: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: false
    },
    is_active: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: true
    }
  }, {
    sequelize,
    tableName: 'company_disbursement_accounts',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "company_disbursement_accounts_pkey",
        unique: true,
        fields: [
          { name: "account_id" },
        ]
      },
      {
        name: "uq_company_default_account",
        unique: true,
        fields: [
        ]
      },
    ]
  });
};
