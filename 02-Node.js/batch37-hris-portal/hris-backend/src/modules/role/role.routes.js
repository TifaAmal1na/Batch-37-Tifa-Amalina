
const express = require("express");

const RoleRepository = require("./role.repository");
const createRoleService = require("./role.service");
const createRoleController = require("./role.controller");
const schemas = require("./role.validator");

const AuthRepository = require("../auth/auth.repository");

const createAuthenticate = require("../../shared/middlewares/authenticate");
const authorize = require("../../shared/middlewares/authorize");
const validate = require("../../shared/middlewares/validate");

// Dependency Injection: Repository -> Service -> Controller
const roleService = createRoleService(
  RoleRepository,
  AuthRepository,
);

const roleController = createRoleController(roleService);

const authenticate = createAuthenticate(AuthRepository);

const router = express.Router();

// Autentikasi untuk seluruh endpoint Role
router.use(authenticate);

// Middleware khusus ADMIN dan SUPER_ADMIN
const roleManagerOnly = (req, res, next) => {
  const roles = req.user?.roles || [];

  const roleCodes = roles.map((role) =>
    typeof role === "string" ? role : role.roleCode,
  );

  const actorRole = roleCodes.includes("SUPER_ADMIN")
    ? "SUPER_ADMIN"
    : roleCodes.includes("ADMIN")
      ? "ADMIN"
      : null;

  if (!actorRole) {
    return res.status(403).json({
      success: false,
      message:
        "Akses ditolak. Hanya ADMIN dan SUPER_ADMIN yang dapat mengakses modul Role.",
    });
  }

  req.actorRole = actorRole;
  next();
};

// Semua endpoint Role hanya untuk ADMIN dan SUPER_ADMIN
router.use(roleManagerOnly);

// GET /api/roles/users
// Melihat seluruh user beserta role
router.get(
  "/users",
  authorize("role:read"),
  roleController.findAllUsers,
);

// GET /api/roles/users/:userId
// Melihat detail user berdasarkan ID
router.get(
  "/users/:userId",
  authorize("role:read"),
  validate({ params: schemas.userIdParam }),
  roleController.findUserById,
);

// PATCH /api/roles/users/:userId
// Mengubah role user
router.patch(
  "/users/:userId",
  authorize("role:update"),
  validate({
    params: schemas.userIdParam,
    body: schemas.updateUserRoleSchema,
  }),
  roleController.updateUserRole,
);

module.exports = router;
