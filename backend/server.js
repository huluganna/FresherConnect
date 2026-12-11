const express = require('express');
const cors = require('cors');
require('dotenv').config();

const { testConnection } = require('./config/db');

// Route imports
const authRoutes = require('./routes/authRoutes');
const experienceRoutes = require('./routes/experienceRoutes');
const jobRoutes = require('./routes/jobRoutes');
const profileRoutes = require('./routes/profileRoutes');

const app = express();
const PORT = process.env.PORT || 5000;

// Core Middleware
app.use(cors());
app.use(express.json());

// API Health Check & Documentation Route
app.get('/', async (req, res) => {
  const dbStatus = await testConnection();
  res.json({
    status: 'success',
    project: 'FresherConnect Backend API',
    database: dbStatus ? 'Connected (MySQL)' : 'Disconnected (Check credentials in .env)',
    timestamp: new Date().toISOString(),
    endpoints: {
      auth: {
        register: 'POST /api/auth/register',
        login: 'POST /api/auth/login',
        me: 'GET /api/auth/me (Protected)'
      },
      experiences: {
        listAll: 'GET /api/experiences',
        getById: 'GET /api/experiences/:id',
        submit: 'POST /api/experiences (Protected)'
      },
      jobs: {
        listPublished: 'GET /api/jobs',
        getById: 'GET /api/jobs/:id',
        createJob: 'POST /api/jobs (Admin Only)',
        updateJob: 'PUT /api/jobs/:id (Admin Only)',
        updateStatus: 'PATCH /api/jobs/:id/status (Admin Only)',
        deleteJob: 'DELETE /api/jobs/:id (Admin Only)'
      },
      profile: {
        getProfile: 'GET /api/profile (Protected)',
        updateProfile: 'PUT /api/profile (Protected)'
      }
    }
  });
});

// Mount API Routes
app.use('/api/auth', authRoutes);
app.use('/api/experiences', experienceRoutes);
app.use('/api/jobs', jobRoutes);
app.use('/api/profile', profileRoutes);

// 404 Catch-All Route
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Cannot ${req.method} ${req.originalUrl}. Route not found.`
  });
});

// Global Error Handler
app.use((err, req, res, next) => {
  console.error('[UNHANDLED ERROR]', err);
  res.status(500).json({
    success: false,
    message: 'An unexpected internal server error occurred.',
    error: err.message
  });
});

// Start Server and verify DB connection
app.listen(PORT, async () => {
  console.log('====================================================');
  console.log(`FresherConnect Server running on port ${PORT}`);
  console.log(`Base URL: http://localhost:${PORT}`);
  console.log('====================================================');
  await testConnection();
});
