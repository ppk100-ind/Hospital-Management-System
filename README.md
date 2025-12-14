# Hospital Management System (Console-Based)

A simple, console-driven Hospital Management System built with Python and MySQL. It supports different user roles (Admin, Receptionist, Doctor, Patient) and provides role-specific operations like managing doctors, receptionists, patients, appointments, medical tests, and reports.

## Features by Role

### Admin
- Login authentication
- Add doctor (auto-generated IDs like `D001`)
- Add receptionist (IDs like `R001`)
- View and search doctors (by name / availability)
- View receptionists list
- View all appointments (joined with patient & doctor names)
- Delete doctor records (also removes corresponding login)
- Delete receptionist records

### Receptionist
- Add patients (auto IDs `P001` etc., optional login creation)
- Create appointments between patient and doctor
- Search doctors (name / availability)
- Search patients by name
- Manage diagnostic tests (CRUD: view, add, update price/description, delete)
- Delete patient records (also removes login)

### Doctor
- View today’s appointments (filtered by current date)
- View patient details during appointment view
- Upload medical reports (diagnosis, prescribed tests, recommendations)
- View own reports with optional date range filter

### Patient
- View own appointments
- View own medical reports
- Search doctors (name / availability)
- View personal information
- Update own information (name, age, gender, phone, email, blood group, medical history)

## Tech Stack
- Python
- MySQL
- Libraries: `mysql-connector-python`, `pandas`, `tabulate`, `pwinput`

## Database Schema Overview
Tables and purpose:
- `users`: Central authentication (userID, username, password, role)
- `admins`: Admin profile (not directly modified in app)
- `doctors`: Doctor roster & availability
- `receptionists`: Receptionist roster & shifts
- `patients`: Patient demographics and history
- `appointments`: Links patients ↔ doctors with date/time & reason; created_by receptionist
- `tests`: Diagnostic tests catalog (updated by receptionists)
- `reports`: Doctor-issued medical reports per patient

### Relationships (Foreign Keys)
- `appointments.patient_id` → `patients.patient_id`
- `appointments.doctor_id` → `doctors.doctor_id`
- `appointments.created_by` → `receptionists.receptionist_id`
- `reports.patient_id` → `patients.patient_id`
- `reports.doctor_id` → `doctors.doctor_id`
- `tests.last_updated_by` → `receptionists.receptionist_id`

### ID Conventions
- Admin: `A###`
- Doctor: `D###`
- Receptionist: `R###`
- Patient: `P###`
IDs auto-increment logically by reading the last existing ID in each respective table.

## Installation & Setup (Windows)

### 1. Clone the Repository
(in cmd)
git clone <your-fork-or-repo-url>
cd pythonsqlP

### 2. Install Python Dependencies
(in cmd)
pip install mysql-connector-python
pip install pandas
pip install tabulate
pip install pwinput

### 3. Set Up MySQL Database
1. Ensure MySQL Server is running locally.
2. Create database (case-insensitive on Windows but match code):
(in sql)
CREATE DATABASE Hospital_Management;

3. Import dump:
mysql -u root -p Hospital_Management < Hospital-Management.sql

4. Confirm tables exist:
(in sql)
SHOW TABLES;

### 4. Configure Credentials
In `main.py`, adjust connection parameters in `get_db_connection()` if your MySQL setup differs:
(python)
return mysql.connector.connect(
    host="localhost",
    user="root",
    password="your-mysql-pass",
    database="Hospital_Management",
)

### 5. Run the Application
(powershell)
python main.py

Select a role, then log in using sample credentials from the `users` table (imported via SQL dump). Example:
- Admin: username `admin1`, password `admin123`
- Doctor: username `doc1`, password `doc123`
- Receptionist: `reception1` / `rec123`
- Patient: `patient1` / `pat123`

## Sample Workflow
1. Admin logs in → adds a new doctor → creates doctor login.
2. Receptionist logs in → adds patient and optionally creates login → schedules appointment.
3. Doctor logs in → views today’s appointments → uploads report for a patient.
4. Patient logs in → views appointments and reports → updates personal info.

## Security & Limitations
- Passwords stored in plain text (recommend hashing with bcrypt/argon2).
- No input validation for dates/time format beyond simple strings.
- No concurrency handling.
- No auditing or soft deletes.
- No error handling for failed DB connections.
- SQL injection largely mitigated via parameterization, but dynamic ID generation queries could be improved.

## Potential Improvements
- Add password hashing and password change workflow.
- Replace string time fields with 'TIME' columns and better validation.
- Add pagination for large result sets.
- Add role-based authorization checks before each action.
- Implement logging and exception handling.
- Add unit tests and integration tests.
- Containerize with Docker (MySQL + app).
- Convert to a web app (Flask / FastAPI) with REST APIs.
- Add search filters (specialization, fees range, experience range).
- Add appointment conflict checking against doctor availability.

## Known Issues
- Deleting doctors/receptionists/patients may orphan related records if foreign keys aren't ON DELETE CASCADE (currently manual deletes; appointments and reports remain referencing deleted doctors/patients).
- Availability stored as free-form text; inconsistent formats possible.
- On facing FOREIGN KEY constraints, run this command in mysql: 
    SET FOREIGN_KEY_CHECKS=0; (current session)
    SET GLOBAL FOREIGN_KEY_CHECKS=0; (globally)

## Data Dump Notes
`Hospital-Management.sql` includes seed data for all tables with sample doctors(10), patients (30), appointments(10), tests(10), and reports(10) to let you explore immediately.

## Running Without Importing Sample Data
You can start with an empty database. Just create required tables (use the same SQL file but omit INSERT sections) and then add records through the interface.

## Troubleshooting
- ModuleNotFoundError: Install dependencies.
- Access denied to MySQL: Verify user/password and MySQL service status.
- "No records found." messages are normal for empty tables.
- Unicode issues: Ensure MySQL uses utf8mb4 (already in dump).

## Contribution Guidelines
1. Fork repository
2. Create feature branch (`feat/<feature-name>`)
3. Submit PR with description & screenshots (optional)
4. Keep code style consistent and avoid hardcoding credentials

## Acknowledgements
Built as a learning project for SQL + Python integration.

---x---