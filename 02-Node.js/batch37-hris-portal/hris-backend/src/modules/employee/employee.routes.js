// src/modules/employee/employee.route.js
const express = require("express");

const EmployeeRepository = require("./employee.repository");
const createEmployeeService = require("./employee.service");
const createEmployeeController = require("./employee.controller");
const schemas = require("./employee.validator");

const AuthRepository = require("../auth/auth.repository");
const createAuthenticate = require("../../shared/middlewares/authenticate");
const authorize = require("../../shared/middlewares/authorize");
const validate = require("../../shared/middlewares/validate");

// Dependency Injection: Repository -> Service -> Controller
const employeeService = createEmployeeService(EmployeeRepository);
const employeeController = createEmployeeController(employeeService);
// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("employee:read"),
  validate({ query: schemas.listEmployeesQuery }),
  employeeController.getAll,
);
router.get(
  "/:id",
  // authorize("employee:read"),
  validate({ params: schemas.employeeIdParam }),
  employeeController.getById,
);
router.post(
  "/",
  // authorize("employee:write"),
  validate({ body: schemas.createEmployeeSchema }),
  employeeController.create,
);

// {{base_dev_url}}/api/employee/6
router.patch(
  "/:id",
  // authorize("employee:write"),
  validate({
    params: schemas.employeeIdParam,
    body: schemas.updateEmployeeSchema,
  }),
  employeeController.update,
);
router.delete(
  "/:id",
  // authorize("employee:delete"),
  validate({ params: schemas.employeeIdParam }),
  employeeController.remove,
);

module.exports = router;
