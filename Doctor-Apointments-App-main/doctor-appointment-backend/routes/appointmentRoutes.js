const router = require("express").Router();
const validate = require("../middleware/validate");
const { bookAppointmentValidator, statusValidator } = require("../middleware/validators/appointmentValidators");

const { protect } = require("../middleware/authMiddleware");
const { allowRoles } = require("../middleware/roleMiddleware");

const {
  bookAppointment,
  getMyAppointments,
  getAllAppointments,
  getDoctorAppointments,
  updateAppointmentStatus,
} = require("../controllers/appointmentController");

router.post("/", protect, allowRoles("patient"), bookAppointmentValidator, validate, bookAppointment);
router.get("/my", protect, allowRoles("patient"), getMyAppointments);

router.get("/", protect, allowRoles("admin"), getAllAppointments);

router.get("/doctor/:doctorId", protect, allowRoles("doctor", "admin"), getDoctorAppointments);
router.put("/:id/status", protect, allowRoles("doctor", "admin"), statusValidator, validate, updateAppointmentStatus);

module.exports = router;
