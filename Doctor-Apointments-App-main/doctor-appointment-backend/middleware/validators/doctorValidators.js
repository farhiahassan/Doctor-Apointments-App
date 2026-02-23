const { body } = require("express-validator");

exports.createDoctorValidator = [
  body("name").trim().notEmpty().withMessage("name is required"),
  body("specialization").trim().notEmpty().withMessage("specialization is required"),
  body("experienceYears").optional().isInt({ min: 0 }).withMessage("experienceYears must be number >= 0"),
  body("description").optional().isString().withMessage("description must be text"),
  body("availableDays").optional().isArray().withMessage("availableDays must be an array"),
  body("timeSlots").optional().isArray().withMessage("timeSlots must be an array"),
];
