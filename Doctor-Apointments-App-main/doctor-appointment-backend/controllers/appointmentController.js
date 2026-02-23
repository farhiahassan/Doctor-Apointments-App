const Appointment = require("../models/Appointment");
const Doctor = require("../models/Doctor");
const mongoose = require("mongoose"); // Necessary for fallback model access

// PATIENT: Book appointment
exports.bookAppointment = async (req, res) => {
  try {
    const { doctorId, date, time, reason } = req.body;

    console.log("--- New Booking Request ---");
    console.log("Incoming Body:", req.body);

    if (!doctorId || !date || !time) {
      return res.status(400).json({ message: "doctorId, date, time are required" });
    }

    // ✅ FIX: Check Doctor collection, fallback to User collection if not found
    let doctor = await Doctor.findById(doctorId);
    if (!doctor) {
      doctor = await mongoose.model("User").findById(doctorId);
    }

    if (!doctor) {
      console.log("❌ Error: Doctor ID not found in any collection:", doctorId);
      return res.status(404).json({ message: "Doctor not found" });
    }

    // Prevent duplicate booking same doctor/date/time
    const exists = await Appointment.findOne({
      doctor: doctorId,
      date,
      time,
      status: { $in: ["pending", "approved"] }
    });

    if (exists) {
      return res.status(400).json({ message: "This time slot is already booked" });
    }

    // Use consistent ID resolution from protect middleware
    const patientId = req.user.id || req.user._id;

    const appointment = await Appointment.create({
      patient: patientId,
      doctor: doctorId,
      date,
      time,
      reason: reason || "",
      status: "pending",
    });

    console.log("✅ SUCCESS: Saved to DB with ID:", appointment._id);
    res.status(201).json({ message: "Appointment booked", appointment });

  } catch (error) {
    console.error("Critical Booking Error:", error.message);
    res.status(500).json({ message: "Server error during booking", error: error.message });
  }
};

// PATIENT: View my appointments
exports.getMyAppointments = async (req, res) => {
  try {
    const patientId = req.user.id || req.user._id;
    const appointments = await Appointment.find({ patient: patientId })
      .populate("doctor", "fullName specialization name")
      .sort({ createdAt: -1 });

    res.status(200).json({ count: appointments.length, appointments });
  } catch (error) {
    res.status(500).json({ message: "Error fetching appointments" });
  }
};

// ADMIN: View all appointments
exports.getAllAppointments = async (req, res) => {
  try {
    const appointments = await Appointment.find()
      .populate("patient", "fullName emailOrPhone role")
      .populate("doctor", "fullName specialization name")
      .sort({ createdAt: -1 });

    res.status(200).json({ count: appointments.length, appointments });
  } catch (error) {
    res.status(500).json({ message: "Error fetching all appointments" });
  }
};

// DOCTOR: View appointment requests
exports.getDoctorAppointments = async (req, res) => {
  try {
    const { doctorId } = req.params;
    const appointments = await Appointment.find({ doctor: doctorId })
      .populate("patient", "fullName emailOrPhone")
      .sort({ createdAt: -1 });

    res.status(200).json({ count: appointments.length, appointments });
  } catch (error) {
    res.status(500).json({ message: "Error fetching doctor appointments" });
  }
};

// DOCTOR: Approve / Reject
exports.updateAppointmentStatus = async (req, res) => {
  try {
    const { status } = req.body;

    if (!["approved", "rejected", "cancelled", "pending"].includes(status)) {
      return res.status(400).json({ message: "Invalid status" });
    }

    const appointment = await Appointment.findById(req.params.id);
    if (!appointment) return res.status(404).json({ message: "Appointment not found" });

    appointment.status = status;
    await appointment.save();

    res.status(200).json({ message: "Status updated", appointment });
  } catch (error) {
    res.status(500).json({ message: "Error updating status" });
  }
};