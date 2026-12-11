const express = require('express');
const router = express.Router();
const experienceController = require('../controllers/experienceController');
const { authenticateToken } = require('../middleware/authMiddleware');

// Public / student browsing endpoints
router.get('/', experienceController.getAllExperiences);
router.get('/:id', experienceController.getExperienceById);

// Protected endpoint: Submitting a new interview experience (Students/Users)
router.post('/', authenticateToken, experienceController.createExperience);

module.exports = router;
