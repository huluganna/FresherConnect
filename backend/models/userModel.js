const { pool } = require('../config/db');

/**
 * User Data Access Model
 * Manages queries for the 'users' table.
 */
class UserModel {
  /**
   * Find a user by their unique email address
   */
  static async findByEmail(email) {
    const query = 'SELECT * FROM users WHERE email = ? LIMIT 1';
    const [rows] = await pool.query(query, [email.toLowerCase().trim()]);
    return rows[0] || null;
  }

  /**
   * Find a user by primary key ID (excludes password hash for safety)
   */
  static async findById(id) {
    const query = `
      SELECT id, name, email, college, branch, graduation_year, role, created_at 
      FROM users 
      WHERE id = ? 
      LIMIT 1
    `;
    const [rows] = await pool.query(query, [id]);
    return rows[0] || null;
  }

  /**
   * Register a new student account
   * Role is strictly enforced as 'student'.
   */
  static async createStudent({ name, email, passwordHash, college, branch, graduation_year }) {
    const query = `
      INSERT INTO users (name, email, password, college, branch, graduation_year, role)
      VALUES (?, ?, ?, ?, ?, ?, 'student')
    `;
    const [result] = await pool.query(query, [
      name.trim(),
      email.toLowerCase().trim(),
      passwordHash,
      college.trim(),
      branch.trim(),
      parseInt(graduation_year, 10)
    ]);
    return result.insertId;
  }

  /**
   * Update student profile fields (name, college, branch, graduation_year)
   * Prevents changing email or role for security.
   */
  static async updateProfile(id, { name, college, branch, graduation_year }) {
    const query = `
      UPDATE users 
      SET name = ?, college = ?, branch = ?, graduation_year = ?
      WHERE id = ?
    `;
    const [result] = await pool.query(query, [
      name.trim(),
      college.trim(),
      branch.trim(),
      parseInt(graduation_year, 10),
      id
    ]);
    return result.affectedRows > 0;
  }
}

module.exports = UserModel;
