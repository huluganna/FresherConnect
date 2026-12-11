const { pool } = require('../config/db');

/**
 * Job Opportunities Data Access Model
 * Manages queries for the 'job_opportunities' table.
 */
class JobModel {
  /**
   * Fetch jobs with company details and author name.
   * By default, status is 'published' (for students).
   * Admins can request status = 'all' or specific status.
   */
  static async getAll({ status = 'published', search = null }) {
    let query = `
      SELECT 
        j.id,
        j.admin_id,
        u.name AS posted_by_admin,
        j.company_id,
        c.company_name,
        c.website AS company_website,
        j.job_title,
        j.description,
        j.eligibility,
        j.location,
        j.application_link,
        DATE_FORMAT(j.deadline, '%Y-%m-%d') AS deadline,
        j.status,
        j.created_at
      FROM job_opportunities j
      JOIN companies c ON j.company_id = c.id
      JOIN users u ON j.admin_id = u.id
      WHERE 1=1
    `;
    const params = [];

    // Filter by status (unless 'all' is explicitly requested by admin)
    if (status && status !== 'all') {
      query += ' AND j.status = ?';
      params.push(status);
    }

    // Filter by search query (matches company name, job title, or location)
    if (search && search.trim() !== '') {
      const term = `%${search.trim()}%`;
      query += ' AND (c.company_name LIKE ? OR j.job_title LIKE ? OR j.location LIKE ?)';
      params.push(term, term, term);
    }

    query += ' ORDER BY j.created_at DESC';

    const [rows] = await pool.query(query, params);
    return rows;
  }

  /**
   * Fetch a single job opportunity by ID
   */
  static async getById(id) {
    const query = `
      SELECT 
        j.id,
        j.admin_id,
        u.name AS posted_by_admin,
        j.company_id,
        c.company_name,
        c.website AS company_website,
        j.job_title,
        j.description,
        j.eligibility,
        j.location,
        j.application_link,
        DATE_FORMAT(j.deadline, '%Y-%m-%d') AS deadline,
        j.status,
        j.created_at
      FROM job_opportunities j
      JOIN companies c ON j.company_id = c.id
      JOIN users u ON j.admin_id = u.id
      WHERE j.id = ?
      LIMIT 1
    `;
    const [rows] = await pool.query(query, [id]);
    return rows[0] || null;
  }

  /**
   * Create a new job opportunity (Admin only)
   */
  static async create({
    adminId,
    companyId,
    jobTitle,
    description,
    eligibility,
    location,
    applicationLink,
    deadline,
    status = 'draft'
  }) {
    const query = `
      INSERT INTO job_opportunities 
      (admin_id, company_id, job_title, description, eligibility, location, application_link, deadline, status)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    const [result] = await pool.query(query, [
      adminId,
      companyId,
      jobTitle.trim(),
      description.trim(),
      eligibility.trim(),
      location.trim(),
      applicationLink.trim(),
      deadline,
      status
    ]);
    return result.insertId;
  }

  /**
   * Update full job opportunity details (Admin only)
   */
  static async update(id, {
    companyId,
    jobTitle,
    description,
    eligibility,
    location,
    applicationLink,
    deadline,
    status
  }) {
    const query = `
      UPDATE job_opportunities 
      SET 
        company_id = COALESCE(?, company_id),
        job_title = COALESCE(?, job_title),
        description = COALESCE(?, description),
        eligibility = COALESCE(?, eligibility),
        location = COALESCE(?, location),
        application_link = COALESCE(?, application_link),
        deadline = COALESCE(?, deadline),
        status = COALESCE(?, status)
      WHERE id = ?
    `;
    const [result] = await pool.query(query, [
      companyId || null,
      jobTitle ? jobTitle.trim() : null,
      description ? description.trim() : null,
      eligibility ? eligibility.trim() : null,
      location ? location.trim() : null,
      applicationLink ? applicationLink.trim() : null,
      deadline || null,
      status || null,
      id
    ]);
    return result.affectedRows > 0;
  }

  /**
   * Quick status update: 'published', 'closed', or 'draft' (Admin only)
   */
  static async updateStatus(id, status) {
    const query = 'UPDATE job_opportunities SET status = ? WHERE id = ?';
    const [result] = await pool.query(query, [status, id]);
    return result.affectedRows > 0;
  }

  /**
   * Delete a job opportunity (Admin only)
   */
  static async delete(id) {
    const query = 'DELETE FROM job_opportunities WHERE id = ?';
    const [result] = await pool.query(query, [id]);
    return result.affectedRows > 0;
  }
}

module.exports = JobModel;
