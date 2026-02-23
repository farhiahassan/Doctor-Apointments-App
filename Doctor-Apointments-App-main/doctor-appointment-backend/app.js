const express = require("express");
const cors = require("cors");

const authRoutes = require("./routes/authRoutes");
const doctorRoutes = require("./routes/doctorRoutes");
const appointmentRoutes = require("./routes/appointmentRoutes");
const adminRoutes = require("./routes/adminRoutes");
const userRoutes = require("./routes/userRoutes");



const { notFound, errorHandler } = require("./middleware/errorMiddleware");

const app = express(); // ✅ MUST be before any app.use

app.use(cors());
app.use(express.json());

// ✅ Routes
app.use("/api/auth", authRoutes);
app.use("/api/doctors", doctorRoutes);
app.use("/api/appointments", appointmentRoutes);
app.use("/api/admin", adminRoutes);
app.use("/api/users", userRoutes);


// ✅ Test route
app.get("/", (req, res) => {
  res.send("Doctor Appointment API is running");
});

// ✅ Not Found + Error handler (must be at bottom)
app.use(notFound);
app.use(errorHandler);

module.exports = app;
