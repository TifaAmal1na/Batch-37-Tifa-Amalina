const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('PayrollDetail', {
    detail_id: {
      autoIncrement: true,
      type: DataTypes.INTEGER,
      allowNull: false,
      primaryKey: true
    },
    payroll_id: {
      type: DataTypes.INTEGER,
      allowNull: false,
      references: {
        model: 'payroll_history',
        key: 'payroll_id'
      }
    },
    component_name: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    amount: {
      type: DataTypes.DECIMAL,
      allowNull: false
    },
    component_type: {
      type: DataTypes.STRING(20),
      allowNull: false
    },
    description: {
      type: DataTypes.STRING(255),
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'payroll_details',
    schema: 'fin',
    timestamps: false,
    indexes: [
      {
        name: "idx_payroll_details_payroll",
        fields: [
          { name: "payroll_id" },
        ]
      },
      {
        name: "payroll_details_pkey",
        unique: true,
        fields: [
          { name: "detail_id" },
        ]
      },
    ]
  });
};
