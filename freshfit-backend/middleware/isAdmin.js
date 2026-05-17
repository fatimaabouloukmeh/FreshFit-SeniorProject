// Gate routes behind an admin role. Must be used AFTER verifyToken so req.user is set.
const isAdmin = (req, res, next) => {
  if (!req.user || req.user.role !== "admin") {
    return res.status(403).json({ message: "Admin access required" });
  }
  next();
};

module.exports = isAdmin;
