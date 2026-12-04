# Marefa (معرفة)

> A learning platform that connects **teachers** and **students**: teachers publish their courses, students subscribe and learn, and the platform reviews every course before it goes live.

<!-- Add a banner or app icon here -->
<!-- ![Marefa](docs/images/banner.png) -->

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

---

## Table of Contents

- [About the Project](#about-the-project)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Screenshots](#screenshots)
- [Design System](#design-system)
- [Future Improvements](#future-improvements)
- [Team](#team)

---

## About the Project

Lessons and courses are scattered between students and teachers, and there is no single trusted place that brings them together.

**Marefa** solves this by giving both sides one app:

- **Teachers** upload their courses, add videos and files, and track students and earnings.
- **Students** browse approved courses, subscribe, pay, and learn inside the app.
- **The platform** reviews each course and approves it before students can see it.

---

## Features

### For Teachers
- Create and upload a new course.
- Wait for platform approval before the course is published.
- Add course videos (via links) and files.
- Edit courses and add new materials at any time.
- Track the **number of subscribed students** per course.
- Track the **earnings** from each course.
- **Withdraw** earnings.

### For Students
- Sign up and log in with email or **Google account**.
- Browse approved courses.
- Subscribe and **pay** inside the app.
- Watch course videos inside the app.
- Access course files.
- Stay logged in with **Remember me**.

### Security
- Authentication with Firebase Auth.
- Courses are visible to students only after approval.
- Secure payment for students and withdrawal for teachers.

---

## Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter & Dart |
| Authentication | Firebase Authentication (email + Google Sign-In) |
| Database | Cloud Firestore |
| Local storage | Hive (keeps the user logged in when "Remember me" is selected) |
| Video playback | `youtube_player_iframe` ^6.0.2, `youtube_player_flutter` ^10.0.1 |

### How videos work
The teacher adds a video link to each lesson. Only the **link** is stored in Cloud Firestore (not the video file). The app reads the link and plays the video inside the app using the YouTube player packages.

### How "Remember me" works
After login, if the user selects **Remember me**, the session is saved locally with Hive, so the app opens directly without logging in again.

---

## Architecture

The app is split by user role. Each part separates the screens from the logic and the data:

- **views / widgets**: what the user sees.
- **services / providers**: logic and communication with Firebase (providers manage state on the teacher side).
- **models**: the data classes.

```
Views & Widgets  ->  Providers & Services  ->  Models  ->  Firebase (Auth, Firestore) / Hive
```

---

## Project Structure

```
lib/
├── general pages/        # Screens shared by all users
├── onboarding/           # Onboarding screens
├── student/
│   ├── models/
│   ├── services/
│   ├── views/
│   └── widgets/
├── teacher/
│   ├── models/
│   ├── providers/
│   ├── services/
│   ├── views/
│   └── widgets/
├── constants.dart        # Shared constants (colors, sizes, ...)
├── firebase_options.dart # Firebase configuration
└── main.dart             # App entry point
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- A Firebase project
- Android Studio or VS Code

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/<your-repo>.git
   cd <your-repo>
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase**
   - Create a project in the [Firebase Console](https://console.firebase.google.com/).
   - Enable **Authentication** (Email/Password and Google).
   - Create a **Cloud Firestore** database.
   - Connect the app to your project:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
     This generates `lib/firebase_options.dart`.
   - For Google Sign-In on Android, add your **SHA-1** key in the Firebase project settings.

4. **Run the app**
   ```bash
   flutter run
   ```

---

## Screenshots

<!-- Put your screenshots in docs/images and update the paths below -->

| Splash | Login | Student Home |
|---|---|---|
| ![Splash](docs/images/splash.png) | ![Login](docs/images/login.png) | ![Home](docs/images/home.png) |

| Course Player | Teacher Dashboard | Earnings |
|---|---|---|
| ![Player](docs/images/player.png) | ![Dashboard](docs/images/dashboard.png) | ![Earnings](docs/images/earnings.png) |

---

## Design System

| Color | Hex | Use |
|---|---|---|
| Primary | `#2E7D5B` | Buttons, active items |
| Primary Dark | `#1F5C42` | Gradients, dark surfaces |
| Large Text | `#081809` | Titles and main text |
| Accent (Orange) | `#F28C28` | Calls to action, highlights |

The app supports **Light and Dark** modes.

---

## Future Improvements

- Notifications for new courses.
- Ratings and comments on courses.
- Course completion certificates.
- Offline lesson downloads.
- Multi-language support.
- A web version of the platform.

---

## Team

| Name | Role |
|---|---|
| **Mostafa Ezzat** | Team Leader |
| Youssef Shawky | [Role] |
| Tasbeeh Ahmed | [Role] |
| Rania Ahmed | [Role] |
| Doha Mohamed | [Role] |

**Supervised by:** Eng. Fady Sameh

---

## License

<!-- Choose a license, e.g. MIT, or remove this section -->
This project was built as an academic project.
