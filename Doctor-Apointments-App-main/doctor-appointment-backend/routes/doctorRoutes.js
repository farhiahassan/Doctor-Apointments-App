const router = require("express").Router();
const validate = require("../middleware/validate");
const { createDoctorValidator } = require("../middleware/validators/doctorValidators");

const { protect } = require("../middleware/authMiddleware");
const { allowRoles } = require("../middleware/roleMiddleware");
const { createDoctor, getDoctors, getDoctorById, updateDoctor, deleteDoctor } = require("../controllers/doctorController");

// Public access to doctor list and details so patients can always fetch doctors
router.get("/", getDoctors);
router.get("/:id", getDoctorById);

router.post("/", protect, allowRoles("admin"), createDoctorValidator, validate, createDoctor);
router.put("/:id", protect, allowRoles("admin"), updateDoctor);
router.delete("/:id", protect, allowRoles("admin"), deleteDoctor);

module.exports = router;
