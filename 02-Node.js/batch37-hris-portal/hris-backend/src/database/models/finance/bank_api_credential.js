const Sequelize = require('sequelize');
module.exports = function(sequelize, DataTypes) {
  return sequelize.define('BankApiCredential', {
    credential_id: {
      type: DataTypes.UUID,
      allowNull: false,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true
    },
    provider_name: {
      type: DataTypes.STRING(100),
      allowNull: false,
      unique: "uq_bank_provider"
    },
    base_url: {
      type: DataTypes.STRING(255),
      allowNull: false
    },
    client_key: {
      type: DataTypes.STRING(100),
      allowNull: false
    },
    client_secret_encrypted: {
      type: DataTypes.TEXT,
      allowNull: false
    },
    webhook_signing_secret: {
      type: DataTypes.TEXT,
      allowNull: false
    },
    is_active: {
      type: DataTypes.BOOLEAN,
      allowNull: false,
      defaultValue: true
    }
  }, {
    sequelize,
    tableName: 'bank_api_credentials',
    schema: 'fin',
    hasTrigger: true,
    timestamps: true,
    indexes: [
      {
        name: "bank_api_credentials_pkey",
        unique: true,
        fields: [
          { name: "credential_id" },
        ]
      },
      {
        name: "uq_bank_provider",
        unique: true,
        fields: [
          { name: "provider_name" },
        ]
      },
    ]
  });
};
