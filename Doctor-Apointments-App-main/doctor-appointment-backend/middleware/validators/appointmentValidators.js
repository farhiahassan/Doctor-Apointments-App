const { body } = require("express-validator");

exports.bookAppointmentValidator = [
  body("doctorId").notEmpty().withMessage("doctorId is required"),
  body("date").notEmpty().withMessage("date is required"), // keep simple string
  body("time").notEmpty().withMessage("time is required"),
  body("reason").optional().isString().withMessage("reason must be text"),
];

exports.statusValidator = [
  body("status")
    .isIn(["pending", "approved", "rejected", "cancelled"])
    .withMessage("Invalid status"),
];
