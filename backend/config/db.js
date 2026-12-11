const mysql = require('mysql2/promise');
require('dotenv').config();

// Create a connection pool to handle multiple concurrent queries efficiently
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'fresher_connect',
  port: parseInt(process.env.DB_PORT, 10) || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Helper function to test the database connection
async function testConnection() {
  try {
    const connection = await pool.getConnection();
    console.log('----------------------------------------------------');
    console.log('[SUCCESS] Database connected successfully!');
    console.log(`[INFO] Connected to MySQL database: "${process.env.DB_NAME || 'fresher_connect'}" at ${process.env.DB_HOST || 'localhost'}:${process.env.DB_PORT || 3306}`);
    console.log('----------------------------------------------------');
    connection.release();
    return true;
  } catch (error) {
    console.error('----------------------------------------------------');
    console.error('[ERROR] Failed to connect to MySQL database!');
    console.error(`[DETAILS] ${error.message}`);
    console.error('[HINT] Verify your DB_HOST, DB_USER, DB_PASSWORD, and DB_NAME in backend/.env');
    console.error('----------------------------------------------------');
    return false;
  }
}

// If executed directly (e.g., node config/db.js), run testConnection
if (require.main === module) {
  testConnection().then((success) => {
    process.exit(success ? 0 : 1);
  });
}

module.exports = {
  pool,
  testConnection
};
