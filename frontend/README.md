# FresherConnect – Flutter Frontend Guide

The frontend for **FresherConnect** is built with **Flutter & Dart**, providing a modern, responsive, and student-friendly mobile interface for college placements and interview preparation.

---

## 1. Application Architecture

```
frontend/lib/
├── models/
│   ├── user_model.dart            # User profile data class (student/admin)
│   ├── experience_model.dart      # Interview experience data class
│   └── job_model.dart             # Job opportunity data class
│
├── services/
│   ├── api_config.dart            # Dynamic Base URL & JWT header builder
│   ├── auth_service.dart          # Login, Register, Profile, and JWT SharedPreferences
│   ├── experience_service.dart    # Interview experience HTTP requests
│   └── job_service.dart           # Job opportunities HTTP requests
│
├── widgets/
│   ├── difficulty_badge.dart      # Color-coded difficulty badges (Easy, Medium, Hard)
│   └── state_views.dart           # LoadingView, EmptyStateView, ErrorStateView
│
├── screens/
│   ├── auth/
│   │   └── login_screen.dart      # Screen 1: Sign In & Registration forms
│   ├── home/
│   │   └── home_screen.dart       # Screen 2: Welcome, Quick Actions & Recent Feeds
│   ├── experiences/
│   │   ├── experiences_screen.dart        # Screen 3: Searchable Interview Experiences
│   │   ├── experience_detail_screen.dart  # Full view of questions & rounds
│   │   └── add_experience_screen.dart     # Share new interview experience form
│   ├── jobs/
│   │   ├── jobs_screen.dart       # Screen 4: Searchable Verified Job Openings
│   │   └── job_detail_screen.dart # Job description & Apply Online launcher
│   ├── profile/
│   │   └── profile_screen.dart    # Screen 5: Student Details, Edit Profile, & Logout
│   └── main_navigation_screen.dart# Bottom Navigation Bar container
│
└── main.dart                      # Flutter entry point & app theme
```

---

## 2. The 5 Main Screens and APIs Used

| Screen | Description | Backend REST APIs Used |
| :--- | :--- | :--- |
| **1. Login / Register** | Tabbed interface with form validation. Displays viva demo login helpers. | `POST /api/auth/login`<br>`POST /api/auth/register` |
| **2. Home** | Welcome banner with student name, quick shortcuts, and top 3 recent experiences & jobs. | `GET /api/profile`<br>`GET /api/experiences`<br>`GET /api/jobs` |
| **3. Interview Experiences** | Searchable list by company name, difficulty chips, full questions/rounds view, and experience submission form. | `GET /api/experiences?company=...`<br>`GET /api/experiences/:id`<br>`POST /api/experiences` (Protected) |
| **4. Job Opportunities** | Verified jobs feed with search by title, company, or location. Details view with "Apply Online" external link launcher. | `GET /api/jobs?search=...`<br>`GET /api/jobs/:id` |
| **5. Student Profile** | Avatar with initials, academic info, edit profile modal sheet, and logout confirmation. | `GET /api/profile` (Protected)<br>`PUT /api/profile` (Protected) |

---

## 3. How to Run the Flutter Application

### Prerequisites
1. Ensure the Node.js backend is running on port 5000:
   ```bash
   cd D:\Projects\FresherConnect\backend
   npm start
   ```
2. Verify MySQL database is active.

### Running on Android Emulator
When running on an Android emulator, the app automatically connects to `http://10.0.2.2:5000/api` (the Android emulator loopback alias to your host PC):
```bash
cd D:\Projects\FresherConnect\frontend
flutter run
```

### Running on Web (Chrome / Edge)
For quick demonstration without an emulator:
```bash
cd D:\Projects\FresherConnect\frontend
flutter run -d chrome
```

### Running on Windows Desktop
```bash
cd D:\Projects\FresherConnect\frontend
flutter run -d windows
```

---

## 4. How JWT Authentication Works in Flutter

1. **Login / Register:** The backend responds with a signed JSON Web Token (JWT).
2. **Local Persistence:** The token is stored on the device using `shared_preferences` under the key `auth_jwt_token`.
3. **Protected Requests:** For every authenticated request (e.g. submitting an experience or updating a profile), `ApiConfig.headers(token: token)` injects:
   ```http
   Authorization: Bearer <jwt_token>
   ```
4. **Logout:** `AuthService.logout()` deletes the stored token and cached user data from `SharedPreferences` and resets navigation back to the login screen.
