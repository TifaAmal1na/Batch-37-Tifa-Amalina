var DataTypes = require("sequelize").DataTypes;
var _Attendance = require("./attendance");
var _BankApiCredential = require("./bank_api_credential");
var _BusinessTrip = require("./business_trip");
var _CompanyDisbursementAccount = require("./company_disbursement_account");
var _EmployeeBankAccount = require("./employee_bank_account");
var _InboundWebhookLog = require("./inbound_webhook_log");
var _Overtime = require("./overtime");
var _PayrollDetail = require("./payroll_detail");
var _PayrollHistory = require("./payroll_history");
var _PayrollRun = require("./payroll_run");
var _PayrollTransferBatch = require("./payroll_transfer_batch");
var _PayrollTransferDetail = require("./payroll_transfer_detail");

function initModels(sequelize) {
  var Attendance = _Attendance(sequelize, DataTypes);
  var BankApiCredential = _BankApiCredential(sequelize, DataTypes);
  var BusinessTrip = _BusinessTrip(sequelize, DataTypes);
  var CompanyDisbursementAccount = _CompanyDisbursementAccount(sequelize, DataTypes);
  var EmployeeBankAccount = _EmployeeBankAccount(sequelize, DataTypes);
  var InboundWebhookLog = _InboundWebhookLog(sequelize, DataTypes);
  var Overtime = _Overtime(sequelize, DataTypes);
  var PayrollDetail = _PayrollDetail(sequelize, DataTypes);
  var PayrollHistory = _PayrollHistory(sequelize, DataTypes);
  var PayrollRun = _PayrollRun(sequelize, DataTypes);
  var PayrollTransferBatch = _PayrollTransferBatch(sequelize, DataTypes);
  var PayrollTransferDetail = _PayrollTransferDetail(sequelize, DataTypes);

  CompanyDisbursementAccount.belongsTo(Department, { as: "department", foreignKey: "department_id"});
  Department.hasMany(CompanyDisbursementAccount, { as: "company_disbursement_accounts", foreignKey: "department_id"});
  PayrollRun.belongsTo(Department, { as: "department", foreignKey: "department_id"});
  Department.hasMany(PayrollRun, { as: "payroll_runs", foreignKey: "department_id"});
  Attendance.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(Attendance, { as: "attendances", foreignKey: "employee_id"});
  BusinessTrip.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(BusinessTrip, { as: "business_trips", foreignKey: "employee_id"});
  EmployeeBankAccount.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(EmployeeBankAccount, { as: "employee_bank_accounts", foreignKey: "employee_id"});
  Overtime.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(Overtime, { as: "overtimes", foreignKey: "employee_id"});
  Overtime.belongsTo(Employee, { as: "approved_by_employee", foreignKey: "approved_by"});
  Employee.hasMany(Overtime, { as: "approved_by_overtimes", foreignKey: "approved_by"});
  PayrollHistory.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(PayrollHistory, { as: "payroll_histories", foreignKey: "employee_id"});
  PayrollRun.belongsTo(Employee, { as: "approved_by_employee", foreignKey: "approved_by"});
  Employee.hasMany(PayrollRun, { as: "payroll_runs", foreignKey: "approved_by"});
  PayrollRun.belongsTo(Employee, { as: "generated_by_employee", foreignKey: "generated_by"});
  Employee.hasMany(PayrollRun, { as: "generated_by_payroll_runs", foreignKey: "generated_by"});
  PayrollTransferDetail.belongsTo(Employee, { as: "employee", foreignKey: "employee_id"});
  Employee.hasMany(PayrollTransferDetail, { as: "payroll_transfer_details", foreignKey: "employee_id"});
  PayrollDetail.belongsTo(PayrollHistory, { as: "payroll", foreignKey: "payroll_id"});
  PayrollHistory.hasMany(PayrollDetail, { as: "payroll_details", foreignKey: "payroll_id"});
  PayrollTransferDetail.belongsTo(PayrollHistory, { as: "payroll", foreignKey: "payroll_id"});
  PayrollHistory.hasMany(PayrollTransferDetail, { as: "payroll_transfer_details", foreignKey: "payroll_id"});
  PayrollHistory.belongsTo(PayrollRun, { as: "run", foreignKey: "run_id"});
  PayrollRun.hasMany(PayrollHistory, { as: "payroll_histories", foreignKey: "run_id"});
  PayrollTransferBatch.belongsTo(PayrollRun, { as: "run", foreignKey: "run_id"});
  PayrollRun.hasMany(PayrollTransferBatch, { as: "payroll_transfer_batches", foreignKey: "run_id"});
  InboundWebhookLog.belongsTo(PayrollTransferBatch, { as: "transfer_batch", foreignKey: "transfer_batch_id"});
  PayrollTransferBatch.hasMany(InboundWebhookLog, { as: "inbound_webhook_logs", foreignKey: "transfer_batch_id"});
  PayrollTransferDetail.belongsTo(PayrollTransferBatch, { as: "transfer_batch", foreignKey: "transfer_batch_id"});
  PayrollTransferBatch.hasMany(PayrollTransferDetail, { as: "payroll_transfer_details", foreignKey: "transfer_batch_id"});
  PayrollRun.belongsTo(SagaInstance, { as: "saga", foreignKey: "saga_id"});
  SagaInstance.hasMany(PayrollRun, { as: "payroll_runs", foreignKey: "saga_id"});
  PayrollTransferBatch.belongsTo(SagaInstance, { as: "saga", foreignKey: "saga_id"});
  SagaInstance.hasMany(PayrollTransferBatch, { as: "payroll_transfer_batches", foreignKey: "saga_id"});

  return {
    Attendance,
    BankApiCredential,
    BusinessTrip,
    CompanyDisbursementAccount,
    EmployeeBankAccount,
    InboundWebhookLog,
    Overtime,
    PayrollDetail,
    PayrollHistory,
    PayrollRun,
    PayrollTransferBatch,
    PayrollTransferDetail,
  };
}
module.exports = initModels;
module.exports.initModels = initModels;
module.exports.default = initModels;
