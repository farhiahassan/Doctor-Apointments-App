const { body } = require("express-validator");

exports.registerValidator = [
  body("fullName").trim().notEmpty().withMessage("fullName is required"),
  body("emailOrPhone").trim().notEmpty().withMessage("emailOrPhone is required"),
  body("password").isLength({ min: 6 }).withMessage("password must be at least 6 chars"),
  body("role").optional().isIn(["patient", "doctor", "admin"]).withMessage("invalid role"),
];

exports.loginValidator = [
  body("emailOrPhone").trim().notEmpty().withMessage("emailOrPhone is required"),
  body("password").notEmpty().withMessage("password is required"),
];
