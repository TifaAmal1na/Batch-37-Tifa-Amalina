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
  EmployeeRepository,
);

const businessTripController =
  createBusinessTripController(businessTripService);

// const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();
// router.use(authenticate);

router.get(
  "/",
  // authorize("trip:read"),
  validate({ query: schemas.listBusinessTripsQuery }),
  businessTripController.getAll,
);

router.get(
  "/:id",
  // authorize("trip:read"),
  validate({ params: schemas.tripIdParam }),
  businessTripController.getById,
);

router.post(
  "/",
  // authorize("trip:write"),
  validate({ body: schemas.createBusinessTripSchema }),
  businessTripController.create,
);

router.patch(
  "/:id",
  // authorize("trip:write"),
  validate({
    params: schemas.tripIdParam,
    body: schemas.updateBusinessTripSchema,
  }),
  businessTripController.update,
);

router.delete(
  "/:id",
  // authorize("trip:delete"),
  validate({ params: schemas.tripIdParam }),
  businessTripController.remove,
);

module.exports = router;
