
const { z } = require("zod");

const userIdParam = z.object({
  userId: z.string().uuid("userId harus berupa UUID yang valid"),
});

const updateUserRoleSchema = z.strictObject({
  role_code: z.enum(
    ["ADMIN", "MANAGER", "USER", "VIEWER"],
    {
      error: "role_code harus ADMIN, MANAGER, USER, atau VIEWER",
    },
  ),
});

module.exports = {
  userIdParam,
  updateUserRoleSchema,
};
