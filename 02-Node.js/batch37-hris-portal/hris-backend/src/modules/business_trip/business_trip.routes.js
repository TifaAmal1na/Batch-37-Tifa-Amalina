// src/modules/trip/trip.route.js
// mendefinisikan endpoint yang tersedia pada modul trip, termasuk HTTP method, middleware, dan controller yang akan dijalankan.
// src/modules/business_trip/business_trip.routes.js

const express = require("express");

const BusinessTripRepository = require("./business_trip.repository");
const EmployeeRepository = require("../employee/employee.repository");

const createBusinessTripService = require("./business_trip.service");
const createBusinessTripController = require("./business_trip.controller");

const schemas = require("./business_trip.validator");
const validate = require("../../shared/middlewares/validate");

// Dependency Injection: Repository -> Service -> Controller
const businessTripService = createBusinessTripService(
  BusinessTripRepository,
  EmployeeRepository
);
const businessTripController =
  createBusinessTripController(businessTripService);
// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("trip:read"),
 validate(schemas.listBusinessTripsQuery, "query"),
  businessTripController.getAll
);
router.get(
  "/:id",
  // authorize("trip:read"),
  validate(schemas.tripIdParam, "params"),
  businessTripController.getById
);
router.post(
  "/",
  // authorize("trip:write"),
  validate(schemas.createBusinessTripSchema, "body"),
  businessTripController.create
);

// {{base_dev_url}}/api/trip/6
router.patch(
  "/:id",
  // authorize("trip:write"),
  validate(schemas.tripIdParam, "params"),
  validate(schemas.updateBusinessTripSchema, "body"),
  businessTripController.update
);
router.delete(
  "/:id",
  // authorize("trip:delete"),
  validate(schemas.tripIdParam, "params"),
  businessTripController.remove
);

module.exports = router;
