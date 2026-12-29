// src/shared/middlewares/errorHandler.js
const {
  UniqueConstraintError,
  ForeignKeyConstraintError,
  ValidationError,
} = require("sequelize");
const AppError = require("../utils/AppError");
const logger = require("../../config/logger");
const config = require("../../config");

const normalize = (err) => {
  if (err instanceof AppError) return err;

  // if (err instanceof UniqueConstraintError) {
  //   console.log("DUPLICATE ERROR:", {
  //     name: err.name,
  //     fields: err.fields,
  //     constraint: err.parent?.constraint,
  //     detail: err.parent?.detail,
  //     table: err.parent?.table,
  //     schema: err.parent?.schema,
  //     original: err.original,
  //   });

  //   return new AppError("Data sudah ada (duplikat)", 409);
  // }

  if (err instanceof ForeignKeyConstraintError)
    return new AppError("Data terkait tidak valid", 409);

  if (err instanceof ValidationError)
    return new AppError(
      "Validasi gagal",
      422,
      err.errors.map((e) => e.message),
    );

  if (err.type === "entity.parse.failed")
    return new AppError("JSON tidak valid", 400);

  return err;
};

// eslint-disable-next-line no-unused-vars
module.exports = (err, req, res, next) => {
  const e = normalize(err);
  const operational = e instanceof AppError;
  const status = operational ? e.statusCode : 500;

  if (!operational || status >= 500) logger.error({ err }, "Unhandled error");

  res.status(status).json({
    success: false,
    message:
      operational || !config.isProd
        ? e.message
        : "Terjadi kesalahan pada server",
    ...(operational && e.errors ? { errors: e.errors } : {}),
    ...(!config.isProd && !operational ? { stack: e.stack } : {}),
  });
};
