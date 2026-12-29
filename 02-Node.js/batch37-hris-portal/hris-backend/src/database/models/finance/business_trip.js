const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('BusinessTrip', {
    trip_id: {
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
    destination: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    start_date: {
      type: DataTypes.DATEONLY,
      allowNull: false
    },
    end_date: {
      type: DataTypes.DATEONLY,
      allowNull: false
    },
    purpose: {
      type: DataTypes.STRING(255),
      allowNull: true
    },
    total_budget: {
      type: DataTypes.DECIMAL,
      allowNull: true
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: true,
      defaultValue: "Planned"
    }
  }, {
    sequelize,
    tableName: 'business_trip',
    schema: 'fin',
    timestamps: true,
    indexes: [
      {
        name: "business_trip_pkey",
        unique: true,
        fields: [
          { name: "trip_id" },
        ]
      },
      {
        name: "idx_trip_employee",
        fields: [
          { name: "employee_id" },
        ]
      },
    ]
  });
};
