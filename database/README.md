# FresherConnect – Database Setup Guide

## 1. Overview
The **FresherConnect** database is designed for MySQL (8.0 or compatible). It contains 4 core tables:

1. **`users`**: Stores student profiles and authorized administrator accounts.
2. **`companies`**: Stores company profiles for interview experiences and job postings.
3. **`interview_experiences`**: Stores interview questions, rounds, and preparation tips shared by students.
4. **`job_opportunities`**: Stores verified job openings published exclusively by administrators.

---

## 2. Relational Schema Diagram (Entity-Relationship)

```
       +-------------------+               +-------------------+
       |       users       |               |     companies     |
       +-------------------+               +-------------------+
       | id (PK)           |               | id (PK)           |
       | name              |               | company_name      |
       | email (UNIQUE)    |               | website           |
       | password (HASH)   |               +-------------------+
       | college           |                         ^
       | branch            |                         |
       | graduation_year   |                         |
       | role (student/adm)|                         |
       +-------------------+                         |
         ^               ^                           |
         | (1:N)         | (1:N)                     |
         |               |                           |
+--------------------+   +-----------------------+   |
|interview_experience|   |   job_opportunities   |   |
+--------------------+   +-----------------------+   |
| id (PK)            |   | id (PK)               |   |
| user_id (FK) ------+   | admin_id (FK) --------+   |
| company_id (FK) ---+---+ company_id (FK) ----------+
| job_role           |   | job_title             |
| interview_date     |   | description           |
| rounds_count       |   | eligibility           |
| questions          |   | location              |
| difficulty         |   | application_link      |
| experience         |   | deadline              |
| preparation_tips   |   | status                |
+--------------------+   +-----------------------+
```

---

## 3. How to Import the Database

### Method A: Using MySQL Command Line Client / Terminal
1. Open your terminal or MySQL command line client.
2. Run:
```bash
mysql -u root -p < schema.sql
```
*(Or specify the absolute path to `schema.sql`)*

### Method B: Using MySQL Workbench
1. Open MySQL Workbench and connect to your local MySQL connection.
2. Click **File -> Open SQL Script...** and select `D:\Projects\FresherConnect\database\schema.sql`.
3. Click the lightning bolt icon (**Execute**) to run the entire script.
4. Refresh the schemas panel on the left to see `fresher_connect`.

---

## 4. Default Seed Accounts for Testing

| Role | Email | Password | Name |
| :--- | :--- | :--- | :--- |
| **Administrator** | `admin@fresherconnect.com` | `Admin@123` | System Admin |
| **Student** | `student@fresherconnect.com` | `Student@123` | Rahul Sharma |
| **Student** | `priya@fresherconnect.com` | `Student@123` | Priya Patel |

*Passwords in `schema.sql` are stored as secure bcrypt hashes.*
