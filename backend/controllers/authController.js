const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const UserModel = require('../models/userModel');
require('dotenv').config();

const JWT_SECRET = process.env.JWT_SECRET || 'fresher_connect_secure_jwt_secret_key_2026';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';

/**
 * Controller: Student Registration
 * Enforces role='student' regardless of any request body attempts.
 */
async function register(req, res) {
  try {
    const { name, email, password, college, branch, graduation_year } = req.body;

    // 1. Validation: Required fields
    if (!name || !email || !password || !college || !branch || !graduation_year) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required: name, email, password, college, branch, and graduation_year.'
      });
    }

    // 2. Validation: Email format
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email.trim())) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid email address.'
      });
    }

    // 3. Validation: Password strength (minimum 6 characters)
    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters long.'
      });
    }

    // 4. Check if email already exists
    const existingUser = await UserModel.findByEmail(email);
    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email address already exists. Please log in.'
      });
    }

    // 5. Hash password with bcrypt
    const saltRounds = 10;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    // 6. Insert new student into database (role is locked to 'student')
    const userId = await UserModel.createStudent({
      name,
      email,
      passwordHash,
      college,
      branch,
      graduation_year
    });

    // 7. Generate JWT access token
    const token = jwt.sign(
      { id: userId, email: email.toLowerCase().trim(), role: 'student', name: name.trim() },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    return res.status(201).json({
      success: true,
      message: 'Student account registered successfully.',
      token,
      user: {
        id: userId,
        name: name.trim(),
        email: email.toLowerCase().trim(),
        college: college.trim(),
        branch: branch.trim(),
        graduation_year: parseInt(graduation_year, 10),
        role: 'student'
      }
    });
  } catch (error) {
    console.error('[ERROR] Registration failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error while creating account.',
      error: error.message
    });
  }
}

/**
 * Controller: User Login (Students and Admins)
 */
async function login(req, res) {
  try {
    const { email, password } = req.body;

    // 1. Validation: Required fields
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required.'
      });
    }

    // 2. Find user by email
    const user = await UserModel.findByEmail(email);
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.'
      });
    }

    // 3. Verify password hash using bcrypt
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.'
      });
    }

    // 4. Generate JWT access token
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role, name: user.name },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    return res.status(200).json({
      success: true,
      message: 'Login successful.',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        college: user.college,
        branch: user.branch,
        graduation_year: user.graduation_year,
        role: user.role
      }
    });
  } catch (error) {
    console.error('[ERROR] Login failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error during login.',
      error: error.message
    });
  }
}

/**
 * Controller: Fetch Current Logged-in User Data
 */
async function getMe(req, res) {
  try {
    const user = await UserModel.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User account not found.'
      });
    }

    return res.status(200).json({
      success: true,
      user
    });
  } catch (error) {
    console.error('[ERROR] Fetch me failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Internal server error while fetching user profile.',
      error: error.message
    });
  }
}

module.exports = {
  register,
  login,
  getMe
};
