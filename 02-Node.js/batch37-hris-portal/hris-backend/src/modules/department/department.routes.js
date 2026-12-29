// src/modules/department/department.route.js
// mendefinisikan endpoint yang tersedia pada modul Department, termasuk HTTP method, middleware, dan controller yang akan dijalankan.
const express = require("express");

const DepartmentRepository = require("./department.repository");
const createDepartmentService = require("./department.service");
const createDepartmentController = require("./department.controller");
const schemas = require("./department.validator");

const AuthRepository = require("../auth/auth.repository");
const createAuthenticate = require("../../shared/middlewares/authenticate");
const authorize = require("../../shared/middlewares/authorize");
const validate = require("../../shared/middlewares/validate"); // bertugas menjalankan validasi berdasarkan schema Zod yang diberikan.

// Dependency Injection: Repository -> Service -> Controller
const departmentService = createDepartmentService(DepartmentRepository);
const departmentController = createDepartmentController(departmentService);
// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("department:read"),
  validate({ query: schemas.listDepartmentsQuery }),
  departmentController.getAll,
);
router.get(
  "/:id",
  // authorize("department:read"),
  validate({ params: schemas.departmentIdParam }),
  departmentController.getById,
);
router.post(
  "/",
  // authorize("department:write"),
  validate({ body: schemas.createDepartmentSchema }),
  departmentController.create,
);

// {{base_dev_url}}/api/department/6
router.patch(
  "/:id",
  // authorize("department:write"),
  validate({
    params: schemas.departmentIdParam,
    body: schemas.updateDepartmentSchema,
  }),
  departmentController.update,
);
router.delete(
  "/:id",
  // authorize("department:delete"),
  validate({ params: schemas.departmentIdParam }),
  departmentController.remove,
);

module.exports = router;
