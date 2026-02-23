const router = require("express").Router();
const { protect } = require("../middleware/authMiddleware");
const { allowRoles } = require("../middleware/roleMiddleware");
const { getAllUsers, blockUser, activateUser } = require("../controllers/adminController");

// Admin only
router.get("/users", protect, allowRoles("admin"), getAllUsers);
router.put("/users/:id/block", protect, allowRoles("admin"), blockUser);
router.put("/users/:id/activate", protect, allowRoles("admin"), activateUser);

module.exports = router;
