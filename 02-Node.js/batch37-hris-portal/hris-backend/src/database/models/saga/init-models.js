var DataTypes = require("sequelize").DataTypes;
var _KafkaOutboxEvent = require("./kafka_outbox_event");
var _SagaInstance = require("./saga_instance");
var _SagaTaskAttempt = require("./saga_task_attempt");
var _SagaTask = require("./saga_task");
var _TaskDefinition = require("./task_definition");

function initModels(sequelize) {
  var KafkaOutboxEvent = _KafkaOutboxEvent(sequelize, DataTypes);
  var SagaInstance = _SagaInstance(sequelize, DataTypes);
  var SagaTaskAttempt = _SagaTaskAttempt(sequelize, DataTypes);
  var SagaTask = _SagaTask(sequelize, DataTypes);
  var TaskDefinition = _TaskDefinition(sequelize, DataTypes);

  SagaTask.belongsTo(Employee, { as: "assigned_to_emp", foreignKey: "assigned_to_emp_id"});
  Employee.hasMany(SagaTask, { as: "saga_tasks", foreignKey: "assigned_to_emp_id"});
  KafkaOutboxEvent.belongsTo(SagaInstance, { as: "saga", foreignKey: "saga_id"});
  SagaInstance.hasMany(KafkaOutboxEvent, { as: "kafka_outbox_events", foreignKey: "saga_id"});
  SagaTask.belongsTo(SagaInstance, { as: "saga", foreignKey: "saga_id"});
  SagaInstance.hasMany(SagaTask, { as: "saga_tasks", foreignKey: "saga_id"});
  KafkaOutboxEvent.belongsTo(SagaTask, { as: "task", foreignKey: "task_id"});
  SagaTask.hasMany(KafkaOutboxEvent, { as: "kafka_outbox_events", foreignKey: "task_id"});
  SagaTaskAttempt.belongsTo(SagaTask, { as: "task", foreignKey: "task_id"});
  SagaTask.hasMany(SagaTaskAttempt, { as: "saga_task_attempts", foreignKey: "task_id"});

  return {
    KafkaOutboxEvent,
    SagaInstance,
    SagaTaskAttempt,
    SagaTask,
    TaskDefinition,
  };
}
module.exports = initModels;
module.exports.initModels = initModels;
module.exports.default = initModels;
