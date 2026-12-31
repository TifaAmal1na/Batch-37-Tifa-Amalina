
const {
  sequelize,
  User,
  Role,
  UserRole,
} = require("../../database/models");

const RoleRepository = {
  findUserById: (userId) =>
    User.findByPk(userId, {
      attributes: ["userId", "username", "email", "fullName"],
      raw: true,
    }),

  findRoleByCode: (roleCode) =>
    Role.findOne({
      where: {
        roleCode,
        isActive: true,
      },
      attributes: ["roleId", "roleCode", "roleName"],
      raw: true,
    }),

  async findAllUsers() {
    const users = await User.findAll({
      attributes: [
        "userId",
        "username",
        "email",
        "fullName",
      ],
      order: [["createdAt", "DESC"]],
      raw: true,
    });

    if (!users.length) return [];

    const userIds = users.map((user) => user.userId);

    const assignments = await UserRole.findAll({
      where: { userId: userIds },
      attributes: [
        "userId",
        "roleId",
        "assignedAt",
        "assignedBy",
        "expiresAt",
      ],
      raw: true,
    });

    const roleIds = [
      ...new Set(assignments.map((item) => item.roleId)),
    ];

    const roles = roleIds.length
      ? await Role.findAll({
          where: { roleId: roleIds },
          attributes: ["roleId", "roleCode", "roleName"],
          raw: true,
        })
      : [];

    return users.map((user) => ({
      ...user,
      roles: assignments
        .filter((item) => item.userId === user.userId)
        .map((assignment) => {
          const role = roles.find(
            (item) => item.roleId === assignment.roleId,
          );

          if (!role) return null;

          return {
            ...role,
            assignedAt: assignment.assignedAt,
            assignedBy: assignment.assignedBy,
            expiresAt: assignment.expiresAt,
          };
        })
        .filter(Boolean),
    }));
  },

  async updateUserRole({
    userId,
    roleId,
    assignedBy,
    actorRole,
  }) {
    return sequelize.transaction(async (transaction) => {
      const user = await User.findByPk(userId, {
        transaction,
        lock: transaction.LOCK.UPDATE,
      });

      if (!user) {
        return { notFound: true };
      }

      const userRoles = await UserRole.findAll({
        where: { userId },
        attributes: ["roleId"],
        transaction,
        raw: true,
      });

      const currentRoleIds = userRoles.map(
        (item) => item.roleId,
      );

      const currentRoles = currentRoleIds.length
        ? await Role.findAll({
            where: { roleId: currentRoleIds },
            attributes: ["roleCode"],
            transaction,
            raw: true,
          })
        : [];

      const currentRoleCodes = currentRoles.map(
        (role) => role.roleCode,
      );

      // SUPER_ADMIN tidak boleh diubah oleh siapa pun.
      if (currentRoleCodes.includes("SUPER_ADMIN")) {
        return { protectedRole: "SUPER_ADMIN" };
      }

      // ADMIN tidak boleh mengubah ADMIN lain.
      if (
        actorRole === "ADMIN" &&
        currentRoleCodes.includes("ADMIN")
      ) {
        return { protectedRole: "ADMIN" };
      }

      // Hapus role sebelumnya.
      await UserRole.destroy({
        where: { userId },
        transaction,
      });

      // Pasang role baru.
      await UserRole.create(
        {
          userId,
          roleId,
          assignedBy,
          assignedAt: new Date(),
          expiresAt: null,
        },
        { transaction },
      );

      return { success: true };
    });
  },

  async findUserWithRoles(userId) {
    const user = await User.findByPk(userId, {
      attributes: [
        "userId",
        "username",
        "email",
        "fullName",
      ],
      raw: true,
    });

    if (!user) return null;

    const userRoles = await UserRole.findAll({
      where: { userId },
      attributes: [
        "roleId",
        "assignedAt",
        "assignedBy",
        "expiresAt",
      ],
      raw: true,
    });

    const roleIds = userRoles.map(
      (item) => item.roleId,
    );

    const roles = roleIds.length
      ? await Role.findAll({
          where: { roleId: roleIds },
          attributes: ["roleId", "roleCode", "roleName"],
          raw: true,
        })
      : [];

    return {
      ...user,
      roles: roles.map((role) => {
        const assignment = userRoles.find(
          (item) => item.roleId === role.roleId,
        );

        return {
          ...role,
          assignedAt: assignment?.assignedAt,
          assignedBy: assignment?.assignedBy,
          expiresAt: assignment?.expiresAt,
        };
      }),
    };
  },
};

module.exports = RoleRepository;
