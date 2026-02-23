const mongoose = require("mongoose");

const appointmentSchema = new mongoose.Schema(
  {
    // References the User who is booking the appointment
    patient: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
    
    // UPDATE: If doctors are stored in the 'User' collection, change ref to "User"
    // If you have a separate Doctor collection, keep it as "Doctor"
    doctor: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true }, 
    
    date: { type: String, required: true },   // e.g. "2026-01-31"
    time: { type: String, required: true },   // e.g. "09:30 AM"
    reason: { type: String, default: "" },
    status: { 
      type: String, 
      enum: ["pending", "approved", "rejected", "cancelled"], 
      default: "pending" 
    }
  },
  { timestamps: true }
);

module.exports = mongoose.model("Appointment", appointmentSchema);