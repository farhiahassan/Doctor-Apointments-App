# Doctor Appointment System - Frontend

This is the Flutter frontend for the Doctor Appointment System.

## Features

- **Authentication**: Login and Registration screens with validation.
- **Home Dashboard**:
  - Search functionality (UI).
  - Upcoming Appointment card.
  - Doctor Categories (scrolling).
  - Top Doctors list (scrolling).
- **Theme**: Custom theme with specific color palette.
- **Routing**: Setup using `go_router`.
- **State Management**: Uses `provider` for authentication state.

## Getting Started

1.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Run the App**:
    ```bash
    flutter run
    ```

## Project Structure

- `lib/core`: Constants and Theme.
- `lib/models`: Data models (User, Doctor, Appointment).
- `lib/providers`: State management providers.
- `lib/screens`: Application screens.
- `lib/widgets`: Reusable UI components.

## Configuration

API Base URL is configured in `lib/core/constants.dart`.
- Web: `http://localhost:5000/api/v1`
- Android Emulator: `http://10.0.2.2:5000/api/v1`

Ensure your backend server is running on port 5000.
