const User = require("../models/User");

exports.getMe = async (req, res) => {
  res.status(200).json({ user: req.user });
};

exports.updateMe = async (req, res) => {
  const { fullName, emailOrPhone } = req.body;

  const user = await User.findByIdAndUpdate(
    req.user._id,
    { ...(fullName && { fullName }), ...(emailOrPhone && { emailOrPhone }) },
    { new: true, runValidators: true }
  ).select("-password");

  res.status(200).json({ message: "Profile updated", user });
};
