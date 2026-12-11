const { pool } = require('../config/db');

/**
 * Company Data Access Model
 * Manages queries for the 'companies' table.
 */
class CompanyModel {
  /**
   * Find an existing company by name, or insert a new one if not found.
   * Ensures company_id is always available without duplicates.
   */
  static async findOrCreate(companyName, website = null) {
    const cleanName = companyName.trim();

    // 1. Check if the company already exists (case-insensitive)
    const selectQuery = 'SELECT id, company_name, website FROM companies WHERE LOWER(company_name) = LOWER(?) LIMIT 1';
    const [existing] = await pool.query(selectQuery, [cleanName]);

    if (existing.length > 0) {
      return existing[0];
    }

    // 2. Insert new company if not found
    const insertQuery = 'INSERT INTO companies (company_name, website) VALUES (?, ?)';
    const [result] = await pool.query(insertQuery, [cleanName, website ? website.trim() : null]);

    return {
      id: result.insertId,
      company_name: cleanName,
      website: website ? website.trim() : null
    };
  }

  /**
   * List all companies
   */
  static async getAll() {
    const query = 'SELECT id, company_name, website FROM companies ORDER BY company_name ASC';
    const [rows] = await pool.query(query);
    return rows;
  }
}

module.exports = CompanyModel;
