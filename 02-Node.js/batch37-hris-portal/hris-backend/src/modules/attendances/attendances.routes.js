const express = require("express");

const AttendanceRepository = require("./attendances.repository");
const EmployeeRepository = require("../employee/employee.repository");
const createAttendanceService = require("./attendances.service");
const createAttendanceController = require("./attendances.controller");
const schemas = require("./attendances.validator");

const AuthRepository = require("../auth/auth.repository");
const createAuthenticate = require("../../shared/middlewares/authenticate");
const authorize = require("../../shared/middlewares/authorize");
const validate = require("../../shared/middlewares/validate");

// Dependency Injection: Repository -> Service -> Controller
const attendanceService = createAttendanceService(
  AttendanceRepository,
  EmployeeRepository,
);

const attendanceController = createAttendanceController(attendanceService);

// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("attendances:read"),
  validate({ query: schemas.listAttendancesQuery }),
  attendanceController.getAll,
);

router.get(
  "/:id",
  // authorize("attendances:read"),
  validate({ params: schemas.attendanceIdParam }),
  attendanceController.getById,
);

router.post(
  "/",
  // authorize("attendances:write"),
  validate({ body: schemas.createAttendanceSchema }),
  attendanceController.create,
);

router.patch(
  "/:id",
  // authorize("attendances:write"),
  validate({
    params: schemas.attendanceIdParam,
    body: schemas.updateAttendanceSchema,
  }),
  attendanceController.update,
);

router.delete(
  "/:id",
  // authorize("attendances:delete"),
  validate({ params: schemas.attendanceIdParam }),
  attendanceController.remove,
);

module.exports = router;
