-- =====================================================================
-- FresherConnect Database Schema
-- Database: fresher_connect
-- Technology: MySQL 8.0+
-- Purpose: Job Opportunities & Interview Experience Sharing App
-- =====================================================================

-- Step 1: Create Database
CREATE DATABASE IF NOT EXISTS fresher_connect
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE fresher_connect;

-- Step 2: Drop existing tables in reverse dependency order (clean setup)
DROP TABLE IF EXISTS job_opportunities;
DROP TABLE IF EXISTS interview_experiences;
DROP TABLE IF EXISTS companies;
DROP TABLE IF EXISTS users;

-- =====================================================================
-- Table 1: users
-- Stores all registered students and authorized administrators.
-- Role-based security: 'student' or 'admin'.
-- =====================================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    college VARCHAR(150) NOT NULL,
    branch VARCHAR(100) NOT NULL,
    graduation_year INT NOT NULL,
    role ENUM('student', 'admin') NOT NULL DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_email (email),
    INDEX idx_user_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- Table 2: companies
-- Stores companies that interview experiences and job postings belong to.
-- Avoids duplicate company name spellings and enables clean relational joins.
-- =====================================================================
CREATE TABLE companies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL UNIQUE,
    website VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_company_name (company_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- Table 3: interview_experiences
-- Stores interview experiences contributed by registered students.
-- Foreign keys link each experience to the author (users) and company (companies).
-- =====================================================================
CREATE TABLE interview_experiences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    company_id INT NOT NULL,
    job_role VARCHAR(100) NOT NULL,
    interview_date DATE NOT NULL,
    rounds_count INT NOT NULL,
    questions TEXT NOT NULL,
    difficulty ENUM('Easy', 'Medium', 'Hard') NOT NULL DEFAULT 'Medium',
    experience TEXT NOT NULL,
    preparation_tips TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_experience_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_experience_company FOREIGN KEY (company_id)
        REFERENCES companies (id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_experience_company (company_id),
    INDEX idx_experience_difficulty (difficulty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- Table 4: job_opportunities
-- Stores job opportunities posted exclusively by verified administrators.
-- Status can be 'draft', 'published', or 'closed'.
-- Students only see jobs where status = 'published'.
-- =====================================================================
CREATE TABLE job_opportunities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    company_id INT NOT NULL,
    job_title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    eligibility VARCHAR(255) NOT NULL,
    location VARCHAR(150) NOT NULL,
    application_link VARCHAR(255) NOT NULL,
    deadline DATE NOT NULL,
    status ENUM('draft', 'published', 'closed') NOT NULL DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_job_admin FOREIGN KEY (admin_id)
        REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_job_company FOREIGN KEY (company_id)
        REFERENCES companies (id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_job_status (status),
    INDEX idx_job_deadline (deadline)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- SEED DATA FOR TESTING & VIVA DEMONSTRATION
-- =====================================================================

-- 1. Insert Pre-Created Admin & Student Accounts
-- Admin Password:   Admin@123   (bcrypt hashed)
-- Student Password: Student@123 (bcrypt hashed)
INSERT INTO users (id, name, email, password, college, branch, graduation_year, role) VALUES
(1, 'System Admin', 'admin@fresherconnect.com', '$2a$10$fp2LsRgnSXrf.PQeEbzCieMvPjp8.6cJfngVR4vNjcGBdb0ut7A2i', 'FresherConnect Admin Cell', 'Placement & Training', 2024, 'admin'),
(2, 'Rahul Sharma', 'student@fresherconnect.com', '$2a$10$U7q8NPiW6W92nS3dgB/pSOXkilAHz8YAQKwq3ydiIWwHFpq4GQhNe', 'National Institute of Technology', 'Computer Science and Engineering', 2025, 'student'),
(3, 'Priya Patel', 'priya@fresherconnect.com', '$2a$10$U7q8NPiW6W92nS3dgB/pSOXkilAHz8YAQKwq3ydiIWwHFpq4GQhNe', 'Government Engineering College', 'Information Technology', 2025, 'student');

-- 2. Insert Popular Companies
INSERT INTO companies (id, company_name, website) VALUES
(1, 'Google', 'https://careers.google.com'),
(2, 'Microsoft', 'https://careers.microsoft.com'),
(3, 'Amazon', 'https://amazon.jobs'),
(4, 'Infosys', 'https://career.infosys.com'),
(5, 'Tata Consultancy Services', 'https://www.tcs.com/careers');

-- 3. Insert Sample Interview Experiences
INSERT INTO interview_experiences 
(id, user_id, company_id, job_role, interview_date, rounds_count, questions, difficulty, experience, preparation_tips) VALUES
(1, 2, 1, 'Associate Software Engineer', '2026-09-15', 3, 
'1. Reverse linked list in groups of K.\n2. Binary tree lowest common ancestor.\n3. OOP principles & SQL query for second highest salary.\n4. Behavioral questions on team conflict handling.', 
'Medium', 
'The interview process was very structured and transparent. Round 1 was an online coding test on HackerRank with 2 DSA problems. Round 2 was a technical interview on Google Meet focusing heavily on Data Structures and time complexity analysis. Round 3 was a managerial and cultural fitment round.', 
'Practice LeetCode medium questions, especially Trees, Graphs, and Dynamic Programming. Be clear while thinking aloud during the technical interview.'),

(2, 3, 4, 'Systems Engineer', '2026-10-02', 2, 
'1. Basic programming in Java (Loops, Strings, Arrays).\n2. Explain polymorphism with a real-life example.\n3. Final year project explanation and role played.', 
'Easy', 
'Round 1 was an aptitude test covering reasoning, English, and pseudocode. Round 2 was a combined technical and HR round. The interviewer was friendly and asked questions based on my resume and project.', 
'Brush up on fundamental OOP concepts, DBMS normalization, and prepare a concise 2-minute elevator pitch for your college project.');

-- 4. Insert Sample Job Opportunities (Posted by Admin user_id = 1)
INSERT INTO job_opportunities 
(id, admin_id, company_id, job_title, description, eligibility, location, application_link, deadline, status) VALUES
(1, 1, 1, 'Software Engineer - University Graduate 2026', 
'Looking for passionate 2026 batch graduates to join our Core Engineering team. You will build scalable systems, write clean code, and collaborate with global engineering teams.', 
'B.Tech / B.E in CS / IT / ECE with 7.0+ CGPA and no active backlogs.', 
'Bengaluru, Karnataka (Hybrid)', 
'https://careers.google.com/jobs/results/', 
'2026-12-31', 
'published'),

(2, 1, 2, 'Support Engineer Intern', 
'Great opportunity for final year students to learn enterprise cloud operations and troubleshoot customer architectural issues on Azure platform.', 
'Final year B.Tech / BCA / MCA students with strong networking fundamentals.', 
'Hyderabad, Telangana', 
'https://careers.microsoft.com/us/en/job/intern-support', 
'2026-12-15', 
'published'),

(3, 1, 3, 'Software Development Engineer - Intern (Draft Demo)', 
'Draft job opening currently in preparation by admin. Not yet visible to students.', 
'Pre-final year engineering students.', 
'Chennai, Tamil Nadu', 
'https://amazon.jobs/intern', 
'2027-01-15', 
'draft');
