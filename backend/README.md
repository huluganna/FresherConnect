# FresherConnect – Backend REST API Guide

This is the backend service for **FresherConnect**, developed using **Node.js**, **Express.js**, and **MySQL 8.0**.

---

## 1. Quick Setup & Configuration

### Step 1: Configure Environment Variables
Inside the `backend/` directory, locate the `.env` file (or copy from `.env.example`):
```bash
cp .env.example .env
```

Open `.env` in any text editor and fill in your local MySQL password:
```env
# Server Configuration
PORT=5000

# Database Configuration (MySQL)
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_actual_mysql_root_password
DB_NAME=fresher_connect
DB_PORT=3306

# Authentication & Security
JWT_SECRET=fresher_connect_secure_jwt_secret_key_2026
JWT_EXPIRES_IN=7d
```

### Step 2: Test Database Connectivity
Before starting the server, you can test your database connection with one command:
```bash
npm run test:db
```
When successful, it will display:
```
[SUCCESS] Database connected successfully!
[INFO] Connected to MySQL database: "fresher_connect" at localhost:3306
```

### Step 3: Install & Start the Server
```bash
npm install
npm start
```
For auto-reloading during development:
```bash
npm run dev
```

---

## 2. Default Seed Accounts (For Testing & Viva)

The database schema pre-populates these default accounts:

| Role | Email | Password | Purpose |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@fresherconnect.com` | `Admin@123` | Adding, editing, publishing, and closing job postings |
| **Student** | `student@fresherconnect.com` | `Student@123` | Browsing jobs, viewing and sharing interview experiences |
| **Student** | `priya@fresherconnect.com` | `Student@123` | Second sample student account |

### How to Safely Reset or Create an Admin Account
If you ever forget the admin password or need to reset it, run this SQL query directly in MySQL:
```sql
-- Password hash for 'Admin@123':
UPDATE users 
SET password = '$2a$10$fp2LsRgnSXrf.PQeEbzCieMvPjp8.6cJfngVR4vNjcGBdb0ut7A2i' 
WHERE email = 'admin@fresherconnect.com';
```

---

## 3. Complete REST API Reference

All requests and responses use JSON format (`Content-Type: application/json`).
Protected routes require the `Authorization` header:
`Authorization: Bearer <your_jwt_token>`

### A. Authentication & User Profile (`/api/auth`, `/api/profile`)

#### 1. Student Registration
* **Endpoint:** `POST /api/auth/register`
* **Access:** Public
* **Security:** Role is strictly forced to `'student'`. Students cannot register as administrators.
* **Request Body:**
```json
{
  "name": "Amit Kumar",
  "email": "amit@example.com",
  "password": "Password@123",
  "college": "BMS College of Engineering",
  "branch": "Information Science",
  "graduation_year": 2026
}
```
* **Response (201 Created):**
```json
{
  "success": true,
  "message": "Student account registered successfully.",
  "token": "eyJhbGciOi...",
  "user": {
    "id": 4,
    "name": "Amit Kumar",
    "email": "amit@example.com",
    "college": "BMS College of Engineering",
    "branch": "Information Science",
    "graduation_year": 2026,
    "role": "student"
  }
}
```

#### 2. User Login
* **Endpoint:** `POST /api/auth/login`
* **Access:** Public (Students & Admins)
* **Request Body:**
```json
{
  "email": "admin@fresherconnect.com",
  "password": "Admin@123"
}
```
* **Response (200 OK):**
```json
{
  "success": true,
  "message": "Login successful.",
  "token": "eyJhbGciOi...",
  "user": {
    "id": 1,
    "name": "System Admin",
    "email": "admin@fresherconnect.com",
    "role": "admin"
  }
}
```

#### 3. View Current User Profile
* **Endpoint:** `GET /api/profile`
* **Access:** Protected (JWT token required)
* **Response (200 OK):** Returns full profile details (id, name, email, college, branch, graduation_year, role).

#### 4. Update Profile
* **Endpoint:** `PUT /api/profile`
* **Access:** Protected (JWT token required)
* **Request Body:**
```json
{
  "name": "Amit Kumar S",
  "college": "BMS College of Engineering",
  "branch": "Computer Science and Engineering",
  "graduation_year": 2026
}
```

---

### B. Interview Experiences (`/api/experiences`)

#### 1. List All Experiences / Search by Company
* **Endpoint:** `GET /api/experiences` or `GET /api/experiences?company=Google`
* **Access:** Public / Student
* **Response (200 OK):** Returns array of experiences joined with company name and student details.

#### 2. View Experience by ID
* **Endpoint:** `GET /api/experiences/:id`
* **Access:** Public / Student
* **Response (200 OK):** Returns complete questions, rounds count, difficulty, tips, and author info.

#### 3. Submit New Interview Experience
* **Endpoint:** `POST /api/experiences`
* **Access:** Protected (Any logged-in student)
* **Request Body:**
```json
{
  "company_name": "Wipro",
  "job_role": "Project Engineer",
  "interview_date": "2026-10-10",
  "rounds_count": 2,
  "questions": "1. Palindrome check.\n2. DBMS joins.\n3. Resume questions.",
  "difficulty": "Easy",
  "experience": "The technical round was straightforward and focused on basic C++ programming.",
  "preparation_tips": "Review your data structures and practice aptitude questions."
}
```

---

### C. Job Opportunities (`/api/jobs`)

#### 1. List Jobs (Student & Public View)
* **Endpoint:** `GET /api/jobs` or `GET /api/jobs?search=Google`
* **Access:** Public / Student (Only returns jobs where `status = 'published'`).
* **Admin Note:** If accessed with an Admin JWT token, you can pass `?status=all`, `?status=draft`, or `?status=closed` to view non-published jobs.

#### 2. View Job Details
* **Endpoint:** `GET /api/jobs/:id`
* **Access:** Public / Student for published jobs; Admin for draft/closed jobs.

#### 3. Create Job Opportunity (Admin Only)
* **Endpoint:** `POST /api/jobs`
* **Access:** Protected (**Admin role required**)
* **Request Body:**
```json
{
  "company_name": "Oracle",
  "job_title": "Associate Software Developer",
  "description": "Develop and test core database engine and cloud services.",
  "eligibility": "B.Tech CS/IT with 7.5+ CGPA",
  "location": "Bengaluru (On-site)",
  "application_link": "https://oracle.com/careers/job123",
  "deadline": "2026-12-31",
  "status": "published"
}
```

#### 4. Edit Job Opportunity (Admin Only)
* **Endpoint:** `PUT /api/jobs/:id`
* **Access:** Protected (**Admin role required**)

#### 5. Change Job Status (Publish / Close) (Admin Only)
* **Endpoint:** `PATCH /api/jobs/:id/status`
* **Access:** Protected (**Admin role required**)
* **Request Body:**
```json
{
  "status": "closed"
}
```

#### 6. Delete Job Opportunity (Admin Only)
* **Endpoint:** `DELETE /api/jobs/:id`
* **Access:** Protected (**Admin role required**)
