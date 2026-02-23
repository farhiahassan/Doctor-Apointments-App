const jwt = require("jsonwebtoken");
const User = require("../models/User");

exports.protect = async (req, res, next) => {
  try {
    console.log("AUTH HEADER RECEIVED:", req.headers.authorization);

    const header = req.headers.authorization;

    if (!header || !header.startsWith("Bearer ")) {
      return res.status(401).json({ message: "Unauthorized: missing token" });
    }

    const token = header.split(" ")[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // ✅ FIX: Check both .id and ._id from the decoded token
    const userId = decoded.id || decoded._id;
    
    const user = await User.findById(userId).select("-password");
    
    if (!user) {
      console.log("❌ AUTH ERROR: User not found for ID:", userId);
      return res.status(401).json({ message: "Unauthorized: user not found" });
    }

    // Attach the full user object to the request
    req.user = user; 
    next();
  } catch (err) {
    console.log("JWT VERIFY ERROR:", err.message);
    return res.status(401).json({ message: "Unauthorized: invalid token" });
  }
};