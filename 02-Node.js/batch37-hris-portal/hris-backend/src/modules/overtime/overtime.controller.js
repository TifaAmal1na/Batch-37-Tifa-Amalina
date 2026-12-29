// src/modules/overtime/overtime.controller.js
const { response } = require('../../shared/utils/response');
const asyncHandler = require('../../shared/utils/asyncHandler');

const createOvertimeController = (overtimeService) => ({
  getAll: asyncHandler(async (req, res) => {
    const { data, pagination } = await overtimeService.getOvertimes(req.validated.query);
    response.paginate(res, data, pagination);
  }),

  getById: asyncHandler(async (req, res) => {
    const data = await overtimeService.getOvertimeById(req.validated.params.id);
    response.success(res, data);
  }),

  create: asyncHandler(async (req, res) => {
    const data = await overtimeService.createOvertime(req.validated.body);
    response.success(res, data, 'Overtime berhasil dibuat', 201);
  }),

  update: asyncHandler(async (req, res) => {
    const data = await overtimeService.updateOvertime(req.validated.params.id, req.validated.body);
    response.success(res, data, 'Overtime berhasil diperbarui');
  }),

  remove: asyncHandler(async (req, res) => {
    await overtimeService.deleteOvertime(req.validated.params.id);
    response.success(res, null, 'Overtime berhasil dihapus');
  }),
});

module.exports = createOvertimeController;