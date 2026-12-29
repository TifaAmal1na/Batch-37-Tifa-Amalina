// src/modules/business_trip/business_trip.controller.js

const { response } = require("../../shared/utils/response");
const asyncHandler = require("../../shared/utils/asyncHandler");

const createBusinessTripController = (businessTripService) => ({
  getAll: asyncHandler(async (req, res) => {
    const { data, pagination } =
      await businessTripService.getBusinessTrips(req.validated.query);

    response.paginate(res, data, pagination);
  }),

  getById: asyncHandler(async (req, res) => {
    const data = await businessTripService.getBusinessTripById(
      req.validated.params.id
    );

    response.success(res, data);
  }),

  create: asyncHandler(async (req, res) => {
    const data = await businessTripService.createBusinessTrip(
      req.validated.body
    );

    response.success(res, data, "Business Trip berhasil dibuat", 201);
  }),

  update: asyncHandler(async (req, res) => {
    const data = await businessTripService.updateBusinessTrip(
      req.validated.params.id,
      req.validated.body
    );

    response.success(res, data, "Business Trip berhasil diperbarui");
  }),

  remove: asyncHandler(async (req, res) => {
    await businessTripService.deleteBusinessTrip(
      req.validated.params.id
    );

    response.success(res, null, "Business Trip berhasil dihapus");
  }),
});

module.exports = createBusinessTripController;