const JobModel = require('../models/jobModel');
const CompanyModel = require('../models/companyModel');

/**
 * Controller: Get Job Opportunities
 * - For regular students / unauthenticated users: returns only 'published' jobs.
 * - For administrators: can filter by ?status=all, ?status=draft, etc.
 * - Supports search: ?search=keyword (company name, job title, location)
 */
async function getAllJobs(req, res) {
  try {
    const { search, status } = req.query;

    // Check if the requester is an admin
    const isAdmin = req.user && req.user.role === 'admin';

    // Non-admins can strictly only see 'published' jobs
    let filterStatus = 'published';
    if (isAdmin && status) {
      filterStatus = status; // admin can pass 'all', 'draft', 'published', 'closed'
    }

    const jobs = await JobModel.getAll({ status: filterStatus, search });

    return res.status(200).json({
      success: true,
      count: jobs.length,
      jobs
    });
  } catch (error) {
    console.error('[ERROR] Fetching jobs failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve job opportunities.',
      error: error.message
    });
  }
}

/**
 * Controller: Get Single Job Opportunity by ID
 */
async function getJobById(req, res) {
  try {
    const { id } = req.params;
    const job = await JobModel.getById(id);

    if (!job) {
      return res.status(404).json({
        success: false,
        message: 'Job opportunity not found.'
      });
    }

    // If job is not published, only admin can view it
    const isAdmin = req.user && req.user.role === 'admin';
    if (job.status !== 'published' && !isAdmin) {
      return res.status(403).json({
        success: false,
        message: 'This job opportunity is not currently available for viewing.'
      });
    }

    return res.status(200).json({
      success: true,
      job
    });
  } catch (error) {
    console.error('[ERROR] Fetching job by ID failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve job details.',
      error: error.message
    });
  }
}

/**
 * Controller: Create Job Opportunity (Admin Only)
 */
async function createJob(req, res) {
  try {
    const {
      company_name,
      company_website,
      job_title,
      description,
      eligibility,
      location,
      application_link,
      deadline,
      status
    } = req.body;

    // 1. Validation: Required fields
    if (
      !company_name ||
      !job_title ||
      !description ||
      !eligibility ||
      !location ||
      !application_link ||
      !deadline
    ) {
      return res.status(400).json({
        success: false,
        message: 'Required fields: company_name, job_title, description, eligibility, location, application_link, and deadline.'
      });
    }

    // 2. Validation: Status enum (defaults to 'published')
    const allowedStatuses = ['draft', 'published', 'closed'];
    const jobStatus = status && allowedStatuses.includes(status) ? status : 'published';

    // 3. Find or auto-create company
    const company = await CompanyModel.findOrCreate(company_name, company_website);

    // 4. Insert job opportunity (linked to admin ID)
    const newJobId = await JobModel.create({
      adminId: req.user.id,
      companyId: company.id,
      jobTitle: job_title,
      description,
      eligibility,
      location,
      applicationLink: application_link,
      deadline,
      status: jobStatus
    });

    const createdJob = await JobModel.getById(newJobId);

    return res.status(201).json({
      success: true,
      message: 'Job opportunity created successfully.',
      job: createdJob
    });
  } catch (error) {
    console.error('[ERROR] Creating job failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to create job opportunity.',
      error: error.message
    });
  }
}

/**
 * Controller: Edit Job Opportunity (Admin Only)
 */
async function updateJob(req, res) {
  try {
    const { id } = req.params;
    const {
      company_name,
      company_website,
      job_title,
      description,
      eligibility,
      location,
      application_link,
      deadline,
      status
    } = req.body;

    // Check if job exists
    const existingJob = await JobModel.getById(id);
    if (!existingJob) {
      return res.status(404).json({
        success: false,
        message: 'Job opportunity not found.'
      });
    }

    let companyId = existingJob.company_id;
    if (company_name && company_name.trim() !== '') {
      const company = await CompanyModel.findOrCreate(company_name, company_website);
      companyId = company.id;
    }

    // If status provided, validate enum
    if (status && !['draft', 'published', 'closed'].includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid status. Allowed values: draft, published, closed.'
      });
    }

    await JobModel.update(id, {
      companyId,
      jobTitle: job_title,
      description,
      eligibility,
      location,
      applicationLink: application_link,
      deadline,
      status
    });

    const updatedJob = await JobModel.getById(id);

    return res.status(200).json({
      success: true,
      message: 'Job opportunity updated successfully.',
      job: updatedJob
    });
  } catch (error) {
    console.error('[ERROR] Updating job failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update job opportunity.',
      error: error.message
    });
  }
}

/**
 * Controller: Update Job Status (Publish / Close / Draft) (Admin Only)
 */
async function updateJobStatus(req, res) {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const allowedStatuses = ['draft', 'published', 'closed'];
    if (!status || !allowedStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Status is required. Allowed values: draft, published, closed.'
      });
    }

    const existingJob = await JobModel.getById(id);
    if (!existingJob) {
      return res.status(404).json({
        success: false,
        message: 'Job opportunity not found.'
      });
    }

    await JobModel.updateStatus(id, status);

    return res.status(200).json({
      success: true,
      message: `Job status successfully updated to '${status}'.`,
      status
    });
  } catch (error) {
    console.error('[ERROR] Updating job status failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to update job status.',
      error: error.message
    });
  }
}

/**
 * Controller: Delete Job Opportunity (Admin Only)
 */
async function deleteJob(req, res) {
  try {
    const { id } = req.params;

    const existingJob = await JobModel.getById(id);
    if (!existingJob) {
      return res.status(404).json({
        success: false,
        message: 'Job opportunity not found.'
      });
    }

    await JobModel.delete(id);

    return res.status(200).json({
      success: true,
      message: 'Job opportunity deleted successfully.'
    });
  } catch (error) {
    console.error('[ERROR] Deleting job failed:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to delete job opportunity.',
      error: error.message
    });
  }
}

module.exports = {
  getAllJobs,
  getJobById,
  createJob,
  updateJob,
  updateJobStatus,
  deleteJob
};
