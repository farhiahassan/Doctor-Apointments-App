const bcrypt = require("bcryptjs");
const User = require("../models/User");
const { signToken } = require("../utils/jwt");

exports.register = async (req, res) => {
  const { fullName, emailOrPhone, password, role } = req.body;

  if (!fullName || !emailOrPhone || !password) {
    return res.status(400).json({ message: "fullName, emailOrPhone, password are required" });
  }

  const exists = await User.findOne({ emailOrPhone });
  if (exists) return res.status(400).json({ message: "User already exists" });

  const hashed = await bcrypt.hash(password, 10);

  const user = await User.create({
    fullName,
    emailOrPhone,
    password: hashed,
    role: role || "patient",
  });

  const token = signToken({ id: user._id, role: user.role });

  res.status(201).json({
    message: "Registered successfully",
    token,
    user: { id: user._id, fullName: user.fullName, emailOrPhone: user.emailOrPhone, role: user.role }
  });
};

exports.login = async (req, res) => {
  const { emailOrPhone, password } = req.body;

  if (!emailOrPhone || !password) {
    return res.status(400).json({ message: "emailOrPhone and password are required" });
  }

  const user = await User.findOne({ emailOrPhone });
  if (!user) return res.status(401).json({ message: "Invalid credentials" });
  if (!user.isActive) return res.status(401).json({ message: "Account is blocked" });

  const ok = await bcrypt.compare(password, user.password);
  if (!ok) return res.status(401).json({ message: "Invalid credentials" });

  const token = signToken({ id: user._id, role: user.role });

  res.status(200).json({
    message: "Login success",
    token,
    user: { id: user._id, fullName: user.fullName, emailOrPhone: user.emailOrPhone, role: user.role }
  });
};
