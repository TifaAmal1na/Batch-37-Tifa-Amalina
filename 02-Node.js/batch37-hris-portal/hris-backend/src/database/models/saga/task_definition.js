const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('TaskDefinition', {
    task_def_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    domain_context: {
      type: DataTypes.STRING(50),
      allowNull: false,
      unique: "uq_task_domain_code"
    },
    task_code: {
      type: DataTypes.STRING(50),
      allowNull: false,
      unique: "uq_task_domain_code"
    },
    task_name: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    sequence_order: {
      type: DataTypes.INTEGER,
      allowNull: false
    },
    task_type: {
      type: DataTypes.STRING(20),
      allowNull: false
    },
    assigned_role: {
      type: DataTypes.STRING(50),
      allowNull: true
    },
    trigger_event: {
      type: DataTypes.STRING(100),
      allowNull: true
    },
    completion_event: {
      type: DataTypes.STRING(100),
      allowNull: true
    },
    timeout_hours: {
      type: DataTypes.INTEGER,
      allowNull: true,
      defaultValue: 24
    },
    is_required: {
      type: DataTypes.BOOLEAN,
      allowNull: true,
      defaultValue: true
    },
    can_skip: {
      type: DataTypes.BOOLEAN,
      allowNull: true,
      defaultValue: false
    },
    retry_count: {
      type: DataTypes.INTEGER,
      allowNull: true,
      defaultValue: 3
    },
    is_active: {
      type: DataTypes.BOOLEAN,
      allowNull: true,
      defaultValue: true
    }
  }, {
    sequelize,
    tableName: 'task_definitions',
    schema: 'saga',
    timestamps: true,
    indexes: [
      {
        name: "task_definitions_pkey",
        unique: true,
        fields: [
          { name: "task_def_id" },
        ]
      },
      {
        name: "uq_task_domain_code",
        unique: true,
        fields: [
          { name: "domain_context" },
          { name: "task_code" },
        ]
      },
    ]
  });
};
