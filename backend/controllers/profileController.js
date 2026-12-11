const UserModel = require('../models/userModel');

/**
 * Controller: Get Current User Profile
 */
async function getProfile(req, res) {
  try {
    const user = await UserModel.findById(req.user.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Profile not found.'
      });
    }

    return res.status(200).json({
      success: true,
      profile: user
    });
  } catch (error) {
    console.error('[ERROR] Fetching profile failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve profile information.',
      error: error.message
    });
  }
}

/**
 * Controller: Update Profile
 * Students can update their name, college, branch, and graduation year.
 * Security rule: Role and email cannot be manipulated here.
 */
async function updateProfile(req, res) {
  try {
    const { name, college, branch, graduation_year } = req.body;

    if (!name || !college || !branch || !graduation_year) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required: name, college, branch, and graduation_year.'
      });
    }

    const gradYear = parseInt(graduation_year, 10);
    if (isNaN(gradYear) || gradYear < 2000 || gradYear > 2040) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid graduation year (e.g. 2025, 2026).'
      });
    }

    const updated = await UserModel.updateProfile(req.user.id, {
      name,
      college,
      branch,
      graduation_year: gradYear
    });

    if (!updated) {
      return res.status(400).json({
        success: false,
        message: 'Unable to update profile. Please verify your data.'
      });
    }

    const updatedProfile = await UserModel.findById(req.user.id);

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      profile: updatedProfile
    });
  } catch (error) {
    console.error('[ERROR] Updating profile failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update profile.',
      error: error.message
    });
  }
}

module.exports = {
  getProfile,
  updateProfile
};
