const jwt = require("jsonwebtoken");// Import jsonwebtoken library for handling JWTs

const JWT_SECRET = process.env.JWT_SECRET || "secretkey";// Secret key for signing JWTs, default

const verifyToken = (req, res, next) => {// Middleware function to verify JWTs in incoming requests=talab 
  const authHeader = req.headers["authorization"];

  if (!authHeader) {// If the Authorization header is missing, return a 401 Unauthorized response
    return res.status(401).json({ message: "Access token required" });
  }

  const token = authHeader.split(" ")[1];// Extract=ye5od  the token from the Authorization

  if (!token) {
    return res.status(401).json({ message: "Access token required" });
  }

  jwt.verify(token, JWT_SECRET, (err, decoded) => {// Verify the token using the secret key,error eza ghalt decoded byee3mol access 3leh w befout 
    if (err) {
      return res.status(403).json({ message: "Invalid or expired token" });
    }

    req.user = decoded;
    next();
  });
};

module.exports = verifyToken;
