const mongoose = require("mongoose");

const doctorSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: "User" }, // link to a user account
    name: { type: String, required: true, trim: true },
    specialization: { type: String, required: true, trim: true },
    experienceYears: { type: Number, default: 0 },
    description: { type: String, default: "", trim: true },
    availableDays: [{ type: String }], // e.g. ["Mon","Tue"]
    timeSlots: [{ type: String }] // e.g. ["09:00 AM","11:00 AM"]
  },
  { timestamps: true }
);

module.exports = mongoose.model("Doctor", doctorSchema);
