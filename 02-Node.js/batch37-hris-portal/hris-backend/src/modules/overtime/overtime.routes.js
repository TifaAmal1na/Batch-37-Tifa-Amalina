// src/modules/overtime/overtime.route.js
const express = require("express");

const OvertimeRepository = require("./overtime.repository");
const EmployeeRepository = require("../employee/employee.repository");

const createOvertimeService = require("./overtime.service");
const createOvertimeController = require("./overtime.controller");
const schemas = require("./overtime.validator");

const AuthRepository = require("../auth/auth.repository");
const createAuthenticate = require("../../shared/middlewares/authenticate");
const authorize = require("../../shared/middlewares/authorize");
const validate = require("../../shared/middlewares/validate");

// Dependency Injection: Repository -> Service -> Controller
const overtimeService = createOvertimeService(
  OvertimeRepository,
  EmployeeRepository,
);
const overtimeController = createOvertimeController(overtimeService);
// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("overtime:read"),
  validate({ query: schemas.listOvertimesQuery }),
  overtimeController.getAll,
);
router.get(
  "/:id",
  // authorize("overtime:read"),
  validate({ params: schemas.overtimeIdParam }),
  overtimeController.getById,
);
router.post(
  "/",
  // authorize("overtime:write"),
  validate({ body: schemas.createOvertimeSchema }),
  overtimeController.create,
);

// {{base_dev_url}}/api/overtime/6
router.patch(
  "/:id",
  // authorize("overtime:write"),
  validate({
    params: schemas.overtimeIdParam,
    body: schemas.updateOvertimeSchema,
  }),
  overtimeController.update,
);
router.delete(
  "/:id",
  // authorize("overtime:delete"),
  validate({ params: schemas.overtimeIdParam }),
  overtimeController.remove,
);

module.exports = router;
