const User = require("../models/User");

// GET /api/admin/users
exports.getAllUsers = async (req, res) => {
  const users = await User.find().select("-password").sort({ createdAt: -1 });
  res.status(200).json({ count: users.length, users });
};

// PUT /api/admin/users/:id/block
exports.blockUser = async (req, res) => {
  const user = await User.findByIdAndUpdate(
    req.params.id,
    { isActive: false },
    { new: true }
  ).select("-password");

  if (!user) return res.status(404).json({ message: "User not found" });

  res.status(200).json({ message: "User blocked", user });
};

// PUT /api/admin/users/:id/activate
exports.activateUser = async (req, res) => {
  const user = await User.findByIdAndUpdate(
    req.params.id,
    { isActive: true },
    { new: true }
  ).select("-password");

  if (!user) return res.status(404).json({ message: "User not found" });

  res.status(200).json({ message: "User activated", user });
};
