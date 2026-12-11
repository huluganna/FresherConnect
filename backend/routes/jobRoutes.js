const express = require('express');
const router = express.Router();
const jobController = require('../controllers/jobController');
const { authenticateToken, requireAdmin, optionalAuth } = require('../middleware/authMiddleware');

// Public / Student endpoints (optionalAuth allows admins to see unpublished jobs if logged in)
router.get('/', optionalAuth, jobController.getAllJobs);
router.get('/:id', optionalAuth, jobController.getJobById);

// Admin-Only Job Management endpoints
router.post('/', authenticateToken, requireAdmin, jobController.createJob);
router.put('/:id', authenticateToken, requireAdmin, jobController.updateJob);
router.patch('/:id/status', authenticateToken, requireAdmin, jobController.updateJobStatus);
router.delete('/:id', authenticateToken, requireAdmin, jobController.deleteJob);

module.exports = router;
