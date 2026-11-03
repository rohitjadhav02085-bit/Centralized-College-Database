# CampusCore — Centralized College Database (Advanced DBMS Mini Project)

A responsive college ERP-style DBMS project based on the original Centralized College Database. The original technology stack is retained: **HTML, CSS, Vanilla JavaScript, Node.js, Express and MySQL 8+**.

## What's improved

- Fully responsive admin dashboard for desktop, tablet and mobile.
- Sidebar navigation with Dashboard, Students, Attendance, Examination, Fees, Faculty & Courses.
- Dashboard KPIs, attendance snapshot, recent enrollment list and quick actions.
- Student enrollment create, search, filter by admission year/department, delete and CSV export.
- Daily attendance register with Present / Absent / Late status and upsert support.
- Examination result listing with marks and grades.
- Fee ledger with paid, partial and pending status plus outstanding balance summary.
- Faculty directory and course catalogue.
- Parameterized SQL queries, validation, foreign keys, indexes, composite keys, CHECK constraints and reporting views.
- Seed dataset: 6 departments, 8 faculty, 10 courses, 60 fictional student enrollments, 120 attendance rows, 60 exam results, 60 fee records and 20 library issue records.

> All names, email addresses and phone numbers in the seed dataset are fictional demonstration data. Replace them with authorized college data before any real use.

## Requirements

- Node.js LTS (18 or newer recommended)
- MySQL Server 8.0+
- MySQL Workbench (recommended, optional)

## Windows setup (VS Code)

1. Extract this ZIP to a folder, for example `C:\DBMS\CampusCore`.
2. Open the extracted folder in VS Code.
3. Open a terminal in the project root (the folder containing `package.json`).
4. Install packages:

   ```bash
   npm install
   ```

5. Start MySQL Server.
6. Open MySQL Workbench, connect to your local MySQL server, open `schema.sql`, and execute the complete script (lightning icon). **This script drops and recreates the project's tables** to install the complete sample dataset. Back up any existing `ccd` database before running it.
7. Copy `.env.example` to `.env` and update your local MySQL password:

   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=YOUR_MYSQL_PASSWORD
   DB_NAME=ccd
   PORT=3000
   ```

   If your MySQL root account has no password, leave `DB_PASSWORD=` empty.
8. Start the app:

   ```bash
   npm start
   ```

9. Open `http://localhost:3000` in Chrome or Edge.

## Useful URLs

- App: `http://localhost:3000`
- Database health: `http://localhost:3000/api/health`
- Dashboard metrics: `http://localhost:3000/api/stats`
- Student records: `http://localhost:3000/api/students`
- CSV export: `http://localhost:3000/api/export/students.csv`

## Database tables

| Table | Purpose |
|---|---|
| `department` | College departments and HOD names |
| `instructor` | Faculty profile and department mapping |
| `courses` | Course catalogue, credits and assigned faculty |
| `student` | Student-course enrollment (composite primary key) |
| `attendance` | Daily attendance; unique per student/course/date |
| `exam_result` | Internal, midterm, end-semester and practical marks |
| `fee_payment` | Fee amount, paid amount, balance and payment status |
| `library_issue` | Library book issue/return tracking |

Reporting views: `v_student_directory`, `v_fee_balance`.

## DBMS concepts to explain in viva

- **Primary keys:** department_id, instructor_id, course_id, and composite `(student_id, course_id)` in student.
- **Foreign keys:** department → instructor/courses; course → student; enrollment → attendance/results/fees/library.
- **One-to-many relationships:** one department has multiple faculty/courses; one course has many student enrollments.
- **Normalization:** separate department, instructor, course, enrollment and transaction entities to reduce repeated data.
- **Joins:** student directory joins enrollment, courses, departments and faculty.
- **Constraints:** NOT NULL, UNIQUE, CHECK, ENUM, composite keys and referential integrity.
- **Indexes:** student name, admission year and email for faster filtering.
- **Views:** reusable student directory and fee balance reports.
- **Upsert:** attendance uses `INSERT ... ON DUPLICATE KEY UPDATE` to update the day's record instead of creating duplicates.
- **Parameterized queries:** user input is passed separately from SQL to reduce SQL injection risk.

## Troubleshooting

- `ECONNREFUSED`: start the MySQL service; verify host and port in `.env`.
- `Access denied`: verify MySQL username/password.
- `Unknown database 'ccd'`: execute `schema.sql` in MySQL Workbench.
- `Cannot find module`: run `npm install` in the project root.
- `EADDRINUSE`: set another port such as `PORT=3001` in `.env` and restart.
- Attendance page empty: check that `schema.sql` was fully executed and that the student seed records exist.

## Project limitations / next scope

This is an educational mini-project, not a production college ERP. It intentionally does not claim secure login or role-based access. Before real deployment, add password hashing, authenticated sessions, role-based authorization, CSRF protection, audit logs, backups, HTTPS, pagination and privacy controls. The results and fee pages currently display seeded records; attendance can be recorded from the UI.
