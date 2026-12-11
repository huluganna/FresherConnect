const jwt = require('jsonwebtoken');
require('dotenv').config();

const JWT_SECRET = process.env.JWT_SECRET || 'fresher_connect_secure_jwt_secret_key_2026';

/**
 * Middleware: Verify JWT Authentication Token (Mandatory)
 * Validates the Authorization header format: "Bearer <token>"
 * Attaches the decoded user payload ({ id, email, role, name }) to req.user.
 */
function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  
  if (!authHeader) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No authorization token provided. Please log in.'
    });
  }

  const parts = authHeader.split(' ');
  if (parts.length !== 2 || parts[0] !== 'Bearer') {
    return res.status(401).json({
      success: false,
      message: 'Invalid authorization format. Format must be "Bearer <TOKEN>".'
    });
  }

  const token = parts[1];

  jwt.verify(token, JWT_SECRET, (err, decodedUser) => {
    if (err) {
      return res.status(403).json({
        success: false,
        message: 'Invalid or expired session token. Please log in again.'
      });
    }

    req.user = decodedUser;
    next();
  });
}

/**
 * Middleware: Optional Authentication
 * If token is present and valid, attaches decoded user to req.user.
 * If token is absent or invalid, still allows request through as unauthenticated.
 */
function optionalAuth(req, res, next) {
  const authHeader = req.headers['authorization'];
  if (!authHeader) {
    return next();
  }

  const parts = authHeader.split(' ');
  if (parts.length === 2 && parts[0] === 'Bearer') {
    jwt.verify(parts[1], JWT_SECRET, (err, decodedUser) => {
      if (!err) {
        req.user = decodedUser;
      }
      next();
    });
  } else {
    next();
  }
}

/**
 * Middleware: Role-Based Access Control (Admin Only)
 * Ensures that only users with role === 'admin' can access the route.
 * Must be used AFTER authenticateToken middleware.
 */
function requireAdmin(req, res, next) {
  if (!req.user || req.user.role !== 'admin') {
    return res.status(403).json({
      success: false,
      message: 'Forbidden. This action requires verified administrator privileges.'
    });
  }
  next();
}

module.exports = {
  authenticateToken,
  optionalAuth,
  requireAdmin
};
