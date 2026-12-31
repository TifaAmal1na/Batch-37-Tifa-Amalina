
const AppError = require("../../shared/utils/AppError");

const createRoleService = (roleRepository, authRepository) => {
  const findUserOrFail = async (userId) => {
    const user = await roleRepository.findUserById(userId);

    if (!user) {
      throw new AppError("User tidak ditemukan", 404);
    }

    return user;
  };

  return {
    async findAllUsers() {
      return roleRepository.findAllUsers();
    },

    async findUserById(userId) {
      const user = await roleRepository.findUserWithRoles(userId);

      if (!user) {
        throw new AppError("User tidak ditemukan", 404);
      }

      return user;
    },

    async updateUserRole(
      userId,
      roleCode,
      assignedBy,
      actorRole,
    ) {
      if (!["SUPER_ADMIN", "ADMIN"].includes(actorRole)) {
        throw new AppError("Akses ditolak", 403);
      }

      if (userId === assignedBy) {
        throw new AppError(
          "Tidak dapat mengubah role akun sendiri",
          403,
        );
      }

      await findUserOrFail(userId);

      // SUPER_ADMIN tidak boleh diberikan melalui endpoint.
      if (roleCode === "SUPER_ADMIN") {
        throw new AppError(
          "Tidak diperbolehkan memberikan role SUPER_ADMIN",
          403,
        );
      }

      // ADMIN hanya boleh memberikan MANAGER, USER, VIEWER.
      if (
        actorRole === "ADMIN" &&
        !["MANAGER", "USER", "VIEWER"].includes(roleCode)
      ) {
        throw new AppError(
          "ADMIN hanya dapat memberikan role MANAGER, USER, atau VIEWER",
          403,
        );
      }

      const role = await roleRepository.findRoleByCode(roleCode);

      if (!role) {
        throw new AppError(
          "Role tidak ditemukan atau tidak aktif",
          404,
        );
      }

      const result = await roleRepository.updateUserRole({
        userId,
        roleId: role.roleId,
        assignedBy,
        actorRole,
      });

      if (result.notFound) {
        throw new AppError("User tidak ditemukan", 404);
      }

      if (result.protectedRole === "SUPER_ADMIN") {
        throw new AppError(
          "Role SUPER_ADMIN tidak dapat diubah",
          403,
        );
      }

      if (result.protectedRole === "ADMIN") {
        throw new AppError(
          "ADMIN tidak diperbolehkan mengubah role ADMIN lain",
          403,
        );
      }

      // Cabut token setelah role berhasil diubah.
      await authRepository.revokeAllUserTokens(
        userId,
        "ROLE_CHANGED",
      );

      return roleRepository.findUserWithRoles(userId);
    },
  };
};

module.exports = createRoleService;
