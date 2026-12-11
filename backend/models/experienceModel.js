const { pool } = require('../config/db');

/**
 * Interview Experience Data Access Model
 * Manages queries for the 'interview_experiences' table.
 */
class ExperienceModel {
  /**
   * Fetch all experiences, optionally filtered by company name
   * Joins companies and users to provide full details for the UI.
   */
  static async getAll(searchCompany = null) {
    let query = `
      SELECT 
        e.id,
        e.user_id,
        u.name AS student_name,
        u.college AS student_college,
        u.branch AS student_branch,
        e.company_id,
        c.company_name,
        c.website AS company_website,
        e.job_role,
        DATE_FORMAT(e.interview_date, '%Y-%m-%d') AS interview_date,
        e.rounds_count,
        e.questions,
        e.difficulty,
        e.experience,
        e.preparation_tips,
        e.created_at
      FROM interview_experiences e
      JOIN companies c ON e.company_id = c.id
      JOIN users u ON e.user_id = u.id
    `;
    const params = [];

    if (searchCompany && searchCompany.trim() !== '') {
      query += ' WHERE c.company_name LIKE ?';
      params.push(`%${searchCompany.trim()}%`);
    }

    query += ' ORDER BY e.created_at DESC';

    const [rows] = await pool.query(query, params);
    return rows;
  }

  /**
   * Fetch a single experience by ID
   */
  static async getById(id) {
    const query = `
      SELECT 
        e.id,
        e.user_id,
        u.name AS student_name,
        u.college AS student_college,
        u.branch AS student_branch,
        e.company_id,
        c.company_name,
        c.website AS company_website,
        e.job_role,
        DATE_FORMAT(e.interview_date, '%Y-%m-%d') AS interview_date,
        e.rounds_count,
        e.questions,
        e.difficulty,
        e.experience,
        e.preparation_tips,
        e.created_at
      FROM interview_experiences e
      JOIN companies c ON e.company_id = c.id
      JOIN users u ON e.user_id = u.id
      WHERE e.id = ?
      LIMIT 1
    `;
    const [rows] = await pool.query(query, [id]);
    return rows[0] || null;
  }

  /**
   * Create a new interview experience
   */
  static async create({
    userId,
    companyId,
    jobRole,
    interviewDate,
    roundsCount,
    questions,
    difficulty,
    experience,
    preparationTips
  }) {
    const query = `
      INSERT INTO interview_experiences 
      (user_id, company_id, job_role, interview_date, rounds_count, questions, difficulty, experience, preparation_tips)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    const [result] = await pool.query(query, [
      userId,
      companyId,
      jobRole.trim(),
      interviewDate,
      parseInt(roundsCount, 10),
      questions.trim(),
      difficulty,
      experience.trim(),
      preparationTips.trim()
    ]);
    return result.insertId;
  }
}

module.exports = ExperienceModel;
