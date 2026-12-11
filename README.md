# FresherConnect – Job Opportunities & Interview Experience Sharing App

A full-stack college Mobile Application Development (MAD) mini-project built with **Flutter**, **Node.js (Express)**, and **MySQL**.

---

## 1. Project Overview
- **Students**: Can register, log in, browse verified job postings, read interview experiences, and contribute their own interview rounds, questions, and tips.
- **Admins**: Pre-created authorized administrators can publish, edit, and close job postings.
- **Rule Enforcement**: Students are strictly prohibited from publishing job postings (enforced by backend JWT role authorization).

---

## 2. Directory Structure

```
FresherConnect/
├── backend/
│   ├── config/          # Database connection pool & environment setup
│   ├── controllers/     # Route logic & request handling
│   ├── middleware/      # JWT authentication & admin authorization
│   ├── models/          # Database queries & SQL operations
│   ├── routes/          # Express API route endpoints
│   ├── .env.example     # Environment variable template
│   ├── package.json     # Node.js dependencies
│   └── server.js        # Server entry point
│
├── frontend/
│   ├── lib/
│   │   ├── models/      # Dart data classes
│   │   ├── screens/     # Application screens (Login, Home, Experiences, Jobs, Profile)
│   │   ├── services/    # API & authentication HTTP client services
│   │   ├── widgets/     # Reusable UI widgets
│   │   └── main.dart    # Flutter entry point
│   └── pubspec.yaml     # Flutter dependencies
│
└── database/
    ├── README.md        # Database import instructions & ER diagram
    └── schema.sql       # MySQL schema and initial seed data
```

---

## 3. Technology Stack
- **Frontend**: Flutter & Dart (Cross-platform Android app)
- **Backend**: Node.js & Express.js (REST API)
- **Database**: MySQL 8.0
- **Authentication**: JWT (JSON Web Tokens) & bcryptjs password hashing
