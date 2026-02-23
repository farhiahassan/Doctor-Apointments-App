const bcrypt = require("bcryptjs");
const Doctor = require("../models/Doctor");
const User = require("../models/User"); // Added this to handle logins

// POST /api/doctors (Admin only)
exports.createDoctor = async (req, res) => {
  // 1. Added email and password to the request body
  const { name, specialization, experienceYears, availableDays, timeSlots, description, email, password } = req.body;

  // 2. Validate all necessary fields
  if (!name || !specialization || !email || !password) {
    return res.status(400).json({ message: "Name, specialization, email, and password are required" });
  }

  try {
    // 3. Create the User record first (The Login Credentials)
    const hashed = await bcrypt.hash(password, 10);
    const newUser = await User.create({
      fullName: name,
      emailOrPhone: email,
      password: hashed, 
      role: "doctor" 
    });

    // 4. Create the Doctor record (The Profile)
    const doctor = await Doctor.create({
      userId: newUser._id, // Links the profile to the login account
      name,
      specialization,
      experienceYears: experienceYears || 0,
      description: description || "",
      availableDays: availableDays || [],
      timeSlots: timeSlots || [],
    });

    res.status(201).json({ message: "Doctor account and profile created", doctor });
  } catch (error) {
    // Handle duplicate email errors
    res.status(500).json({ message: error.message });
  }
};

// GET /api/doctors (Any logged-in user)
exports.getDoctors = async (req, res) => {
  try {
    const doctors = await Doctor.find().sort({ createdAt: -1 });

    if (doctors.length > 0) {
      return res.status(200).json({ count: doctors.length, doctors });
    }

    // Fallback: If no Doctor profiles exist, list Users with role "doctor"
    const users = await User.find({ role: "doctor" }).select("-password").sort({ createdAt: -1 });
    const fallbackDoctors = users.map((user) => ({
      _id: user._id,
      userId: user._id,
      name: user.fullName,
      specialization: "General",
      experienceYears: 0,
      description: "General practitioner focused on patient wellness.",
      availableDays: [],
      timeSlots: [],
    }));

    return res.status(200).json({ count: fallbackDoctors.length, doctors: fallbackDoctors });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// GET /api/doctors/:id (Any logged-in user)
exports.getDoctorById = async (req, res) => {
  try {
    let doctor = await Doctor.findById(req.params.id);
    if (!doctor) {
      const user = await User.findById(req.params.id).select("-password");
      if (!user || user.role !== "doctor") {
        return res.status(404).json({ message: "Doctor not found" });
      }
      doctor = {
        _id: user._id,
        userId: user._id,
        name: user.fullName,
        specialization: "General",
        experienceYears: 0,
        availableDays: [],
        timeSlots: [],
      };
    }
    res.status(200).json({ doctor });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// PUT /api/doctors/:id (Admin only)
exports.updateDoctor = async (req, res) => {
  try {
    const doctor = await Doctor.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });

    if (!doctor) return res.status(404).json({ message: "Doctor not found" });
    res.status(200).json({ message: "Doctor updated", doctor });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// DELETE /api/doctors/:id (Admin only)
exports.deleteDoctor = async (req, res) => {
  try {
    // Optional: Delete the associated User account as well
    const doctor = await Doctor.findByIdAndDelete(req.params.id);
    if (!doctor) return res.status(404).json({ message: "Doctor not found" });

    res.status(200).json({ message: "Doctor deleted" });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};
