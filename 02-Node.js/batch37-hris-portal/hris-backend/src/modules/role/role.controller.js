
const { response } = require("../../shared/utils/response");
const asyncHandler = require("../../shared/utils/asyncHandler");

const createRoleController = (roleService) => ({
  findAllUsers: asyncHandler(async (req, res) => {
    const data = await roleService.findAllUsers();

    response.success(
      res,
      data,
      "Daftar user berhasil ditemukan",
    );
  }),

  findUserById: asyncHandler(async (req, res) => {
    const { userId } = req.validated.params;

    const data = await roleService.findUserById(userId);

    response.success(
      res,
      data,
      "Detail user berhasil ditemukan",
    );
  }),

  updateUserRole: asyncHandler(async (req, res) => {
    const { userId } = req.validated.params;
    const { role_code } = req.validated.body;

    const actorRole = req.actorRole;

    const data = await roleService.updateUserRole(
      userId,
      role_code,
      req.user.userId,
      actorRole,
    );

    response.success(
      res,
      data,
      "Role user berhasil diperbarui",
    );
  }),
});

module.exports = createRoleController;
