const { response } = require("../../shared/utils/response");
const asyncHandler = require("../../shared/utils/asyncHandler");

const createAttendanceController = (attendanceService) => ({
  getAll: asyncHandler(async (req, res) => {
    const { data, pagination } = await attendanceService.getAttendances(
      req.validated.query,
    );

    response.paginate(res, data, pagination);
  }),

  getById: asyncHandler(async (req, res) => {
    const data = await attendanceService.getAttendanceById(
      req.validated.params.id,
    );

    response.success(res, data);
  }),

  create: asyncHandler(async (req, res) => {
    const data = await attendanceService.createAttendance(req.validated.body);

    response.success(res, data, "Attendance berhasil dibuat", 201);
  }),

  update: asyncHandler(async (req, res) => {
    const data = await attendanceService.updateAttendance(
      req.validated.params.id,
      req.validated.body,
    );

    response.success(res, data, "Attendance berhasil diperbarui");
  }),

  remove: asyncHandler(async (req, res) => {
    await attendanceService.deleteAttendance(req.validated.params.id);

    response.success(res, null, "Attendance berhasil dihapus");
  }),
});

module.exports = createAttendanceController;
