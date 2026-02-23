# 🏥 Doctor Appointment Booking API

A robust and secure backend system for managing doctor appointments. This API provides comprehensive features for users (patients), doctors, and administrators to manage accounts, profiles, and appointment schedules.

## 🚀 Features

- **User Authentication**: Secure Login & Registration using JWT and BcryptJS.
- **Role-Based Access Control (RBAC)**: Distinct permissions for `patient`, `doctor`, and `admin`.
- **Doctor Management**: Create, Read, Update, and Delete doctor profiles.
- **Appointment System**: Book, view, and update the status of appointments.
- **Admin Dashboard**: Manage users, block/activate accounts, and oversee all appointments.
- **Validation**: Strict request validation using `express-validator`.
- **Error Handling**: Centralized error and 404 handling middleware.

---

## 🛠️ Tech Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MongoDB (via Mongoose)
- **Security**: JWT (JSON Web Tokens), BcryptJS
- **Validation**: Express-Validator
- **Environment**: Dotenv

---

## ⚙️ Installation & Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd doctor-appointment-backend
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Configure Environment Variables**:
   Create a `.env` file in the root directory and add the following:
   ```env
   PORT=5000
   MONGO_URI=mongodb://127.0.0.1:27017/doctorApp
   JWT_SECRET=your_super_secret_key
   JWT_EXPIRES=7d
   ```

4. **Run the application**:
   - For development (with nodemon):
     ```bash
     npm run dev
     ```
   - For production:
     ```bash
     npm start
     ```

---

## 📖 API Documentation

### 🔐 Authentication (`/api/auth`)

| Method | Endpoint    | Description          | Access |
| :----- | :---------- | :------------------- | :----- |
| POST   | `/register` | Register a new user  | Public |
| POST   | `/login`    | Login to get a token | Public |

#### Register User
```json
// POST /api/auth/register
{
  "fullName": "John Doe",
  "emailOrPhone": "john@example.com",
  "password": "password123",
  "role": "patient" // optional: patient, doctor, admin (default: patient)
}
```

#### Login User
```json
// POST /api/auth/login
{
  "emailOrPhone": "john@example.com",
  "password": "password123"
}
```

---

### 👨‍⚕️ Doctors (`/api/doctors`)

| Method | Endpoint | Description | Access |
| :--- | :--- | :--- | :--- |
| GET | `/` | List all doctors | Authenticated |
| GET | `/:id` | Get details of a doctor | Authenticated |
| POST | `/` | Create a new doctor | Admin Only |
| PUT | `/:id` | Update doctor details | Admin Only |
| DELETE| `/:id` | Remove a doctor | Admin Only |

#### Create Doctor
```json
// POST /api/doctors
{
  "name": "Dr. Sarah Smith",
  "specialization": "Cardiologist",
  "experienceYears": 10,
  "availableDays": ["Mon", "Wed", "Fri"],
  "timeSlots": ["09:00 AM", "11:00 AM", "02:00 PM"]
}
```

---

### 📅 Appointments (`/api/appointments`)

| Method | Endpoint | Description | Access |
| :--- | :--- | :--- | :--- |
| POST | `/` | Book an appointment | Patient Only |
| GET | `/my` | Get user's appointments | Patient Only |
| GET | `/` | Get all appointments | Admin Only |
| GET | `/doctor/:id`| Get doctor's schedule | Doctor/Admin |
| PUT | `/:id/status`| Update status | Doctor/Admin |

#### Book Appointment
```json
// POST /api/appointments
{
  "doctorId": "DOCTOR_ID_HERE",
  "date": "2024-05-20",
  "time": "09:00 AM",
  "reason": "Regular checkup"
}
```

#### Update Status
```json
// PUT /api/appointments/:id/status
{
  "status": "approved" // options: pending, approved, rejected, cancelled
}
```

---

### 👤 User Profile (`/api/users`)

| Method | Endpoint | Description | Access |
| :--- | :--- | :--- | :--- |
| GET | `/me` | Get current user's profile | Authenticated |
| PUT | `/me` | Update current user's profile | Authenticated |

---

### 🛡️ Admin Actions (`/api/admin`)

| Method | Endpoint | Description | Access |
| :--- | :--- | :--- | :--- |
| GET | `/users` | List all registered users | Admin Only |
| PUT | `/users/:id/block` | Block a user account | Admin Only |
| PUT | `/users/:id/activate`| Unblock a user account | Admin Only |

---

## 📁 Project Structure

```text
doctor-appointment-backend/
├── config/             # Database connection setup
├── controllers/        # Request handlers & logic
├── middleware/         # Auth, Roles, Error & Validation middlewares
├── models/             # Mongoose Schemas (User, Doctor, Appointment)
├── routes/             # API Route definitions
├── utils/              # Helper functions (JWT generator, etc.)
├── app.js              # Express app initialization
├── server.js           # Server entry point
└── .env                # Environment variables (secret)
```

---

## 🔒 Security Measures

- **JWT Authentication**: Protected routes require a Bearer Token in the Headers.
- **Password Hashing**: Passwords are encrypted using BcryptJS before storage.
- **Input Validation**: All incoming data is sanitized and validated.
- **CORS**: Configured to handle cross-origin requests securely.

---

## 📄 License
This project is licensed under the ISC License.
