const ExperienceModel = require('../models/experienceModel');
const CompanyModel = require('../models/companyModel');

/**
 * Controller: Get All Interview Experiences
 * Supports query parameter: ?company=xyz
 */
async function getAllExperiences(req, res) {
  try {
    const { company } = req.query;
    const experiences = await ExperienceModel.getAll(company);

    return res.status(200).json({
      success: true,
      count: experiences.length,
      experiences
    });
  } catch (error) {
    console.error('[ERROR] Fetching experiences failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve interview experiences.',
      error: error.message
    });
  }
}

/**
 * Controller: Get Single Interview Experience by ID
 */
async function getExperienceById(req, res) {
  try {
    const { id } = req.params;
    const experience = await ExperienceModel.getById(id);

    if (!experience) {
      return res.status(404).json({
        success: false,
        message: 'Interview experience not found.'
      });
    }

    return res.status(200).json({
      success: true,
      experience
    });
  } catch (error) {
    console.error('[ERROR] Fetching experience by ID failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve interview experience details.',
      error: error.message
    });
  }
}

/**
 * Controller: Submit New Interview Experience
 * Authenticated students and users can share their interview stories.
 */
async function createExperience(req, res) {
  try {
    const {
      company_name,
      company_website,
      job_role,
      interview_date,
      rounds_count,
      questions,
      difficulty,
      experience,
      preparation_tips
    } = req.body;

    // 1. Validation: Required fields
    if (
      !company_name ||
      !job_role ||
      !interview_date ||
      rounds_count === undefined ||
      !questions ||
      !difficulty ||
      !experience ||
      !preparation_tips
    ) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required: company_name, job_role, interview_date, rounds_count, questions, difficulty, experience, and preparation_tips.'
      });
    }

    // 2. Validation: Difficulty level enum check
    const validDifficulties = ['Easy', 'Medium', 'Hard'];
    if (!validDifficulties.includes(difficulty)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid difficulty level. Allowed values: Easy, Medium, Hard.'
      });
    }

    // 3. Validation: Rounds count must be a positive integer
    const rounds = parseInt(rounds_count, 10);
    if (isNaN(rounds) || rounds <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Rounds count must be a positive number greater than 0.'
      });
    }

    // 4. Find or auto-create company to maintain normalized relational structure
    const company = await CompanyModel.findOrCreate(company_name, company_website);

    // 5. Insert experience linked to the authenticated user
    const newExperienceId = await ExperienceModel.create({
      userId: req.user.id,
      companyId: company.id,
      jobRole: job_role,
      interviewDate: interview_date,
      roundsCount: rounds,
      questions,
      difficulty,
      experience,
      preparationTips: preparation_tips
    });

    // 6. Fetch full record with joins for immediate response
    const createdRecord = await ExperienceModel.getById(newExperienceId);

    return res.status(201).json({
      success: true,
      message: 'Interview experience shared successfully. Thank you for helping fellow students!',
      experience: createdRecord
    });
  } catch (error) {
    console.error('[ERROR] Creating interview experience failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to save interview experience.',
      error: error.message
    });
  }
}

module.exports = {
  getAllExperiences,
  getExperienceById,
  createExperience
};
