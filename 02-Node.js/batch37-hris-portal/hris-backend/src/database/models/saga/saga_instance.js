const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('SagaInstance', {
    saga_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    domain_context: {
      type: DataTypes.STRING(50),
      allowNull: false,
      unique: "uq_saga_domain_ref"
    },
    reference_id: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: "uq_saga_domain_ref"
    },
    status: {
      type: DataTypes.STRING(20),
      allowNull: false,
      defaultValue: "IN_PROGRESS"
    },
    current_step_code: {
      type: DataTypes.STRING(50),
      allowNull: true
    }
  }, {
    sequelize,
    tableName: 'saga_instances',
    schema: 'saga',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "saga_instances_pkey",
        unique: true,
        fields: [
          { name: "saga_id" },
        ]
      },
      {
        name: "uq_saga_domain_ref",
        unique: true,
        fields: [
          { name: "domain_context" },
          { name: "reference_id" },
        ]
      },
    ]
  });
};
