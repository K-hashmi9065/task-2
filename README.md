# 🏢 Internal MVP Ops App

A production-ready internal business operations application built with **Flutter**, following **Clean Architecture** principles and powered by **Firebase**.

---

## 📋 Table of Contents

- [Tech Stack](#-tech-stack)
- [App Architecture](#-app-architecture)
- [Folder Structure](#-folder-structure)
- [Firebase Structure](#-firebase-structure)
- [Role Logic & Access Control](#-role-logic--access-control)
- [Authentication Flow](#-authentication-flow)
- [Navigation & Routing](#-navigation--routing)
- [Features Overview](#-features-overview)
- [State Management](#-state-management)
- [Error Handling](#-error-handling)
- [Theme & Design System](#-theme--design-system)
- [Setup & Getting Started](#-setup--getting-started)

---

## 🛠 Tech Stack

| Category           | Package / Tool                          |
| ------------------ | --------------------------------------- |
| UI Framework       | Flutter (Material 3)                    |
| State Management   | `flutter_riverpod` ^3.1.0               |
| Navigation         | `go_router` ^17.1.0                     |
| Responsive UI      | `flutter_screenutil` ^5.9.3             |
| Backend / Auth     | Firebase Auth ^6.2.0                    |
| Database           | Cloud Firestore ^6.1.3                  |
| Google Sign-In     | `google_sign_in` ^6.2.2                 |
| Immutable Models   | `freezed` + `freezed_annotation`        |
| JSON Serialization | `json_serializable` + `json_annotation` |
| Functional Either  | `dartz` ^0.10.1                         |
| Logging            | `logger` ^2.6.2                         |
| Date Formatting    | `intl` ^0.20.2                          |

---

## 🏛 App Architecture

This app follows **Clean Architecture** — a layered design where each feature is self-contained and dependencies only point inward (toward the domain).

```
┌──────────────────────────────────────────────────┐
│                 Presentation Layer                │
│  (Screens, Widgets, Riverpod Providers/Notifiers) │
├──────────────────────────────────────────────────┤
│                   Domain Layer                    │
│     (Entities, Repository Interfaces, Use Cases)  │
├──────────────────────────────────────────────────┤
│                    Data Layer                     │
│  (Repository Implementations, Firebase/API calls) │
└──────────────────────────────────────────────────┘
```

### Layer Responsibilities

#### 🎨 Presentation Layer

- **Screens** — Flutter Widgets rendered to the user.
- **Providers** — Riverpod `AsyncNotifier` classes that hold state and call the domain repositories.
- Depends on the **domain layer** only. Never touches Firebase directly.

#### 🧠 Domain Layer

- **Entities** — Immutable data models (generated with `freezed`) representing core business objects.
- **Repository Interfaces** — Abstract Dart classes that define _what_ can be done, not _how_.
- No Flutter, no Firebase, no external dependencies. Pure Dart.

#### 🗄 Data Layer

- **Repository Implementations** — Concrete classes that talk to Firebase Auth, Firestore, etc.
- Converts raw Firestore data into domain entities via `fromJson`.
- Returns `Either<Failure, T>` from `dartz`, so errors are handled explicitly.

---

## 📁 Folder Structure

```
lib/
├── main.dart                          # App entry point – Firebase init, ProviderScope
├── firebase_options.dart              # Auto-generated Firebase config
│
├── core/                              # Shared, feature-agnostic code
│   ├── errors/
│   │   └── failure.dart              # Failure types: AuthFailure, ServerFailure, CacheFailure
│   ├── theme/
│   │   └── app_theme.dart            # Material 3 theme, color tokens, widget themes
│   └── utils/
│       └── logger.dart               # Global logger instance
│
├── routes/
│   └── router.dart                   # GoRouter config, route guards, role-based redirects
│
└── features/
    ├── auth/                          # Authentication feature
    │   ├── data/
    │   │   └── repositories/
    │   │       └── auth_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── user_entity.dart   # uid, name, email, role (freezed)
    │   │   └── repositories/
    │   │       └── auth_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── auth_provider.dart # AuthNotifier, authStateProvider, authRepositoryProvider
    │       └── screens/
    │           ├── login_screen.dart
    │           └── signup_screen.dart
    │
    ├── tasks/                         # Task management feature
    │   ├── data/repositories/task_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/task_entity.dart   # id, title, description, assignedTo, status, dueDate…
    │   │   └── repositories/task_repository.dart
    │   └── presentation/
    │       ├── providers/task_provider.dart
    │       └── screens/
    │           ├── admin_dashboard.dart
    │           ├── staff_dashboard.dart
    │           └── create_edit_task_screen.dart
    │
    ├── activity/                      # Activity / audit log feature
    │   ├── data/repositories/activity_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/activity_entity.dart  # id, taskId, action, timestamp, userId?
    │   │   └── repositories/activity_repository.dart
    │   └── presentation/
    │       ├── providers/activity_provider.dart
    │       └── screens/activity_screen.dart
    │
    └── instructions/                  # Admin-to-team instructions feature
        ├── data/repositories/instruction_repository_impl.dart
        ├── domain/
        │   ├── entities/instruction_entity.dart  # id, title, message, createdAt
        │   └── repositories/instruction_repository.dart
        └── presentation/
            ├── providers/instruction_provider.dart
            └── screens/instructions_screen.dart
```

---

## 🔥 Firebase Structure

### Firebase Auth

Firebase Authentication is the single source of truth for session state. The app supports:

- **Email / Password** sign-in and registration
- **Google Sign-In** (via `google_sign_in` + Firebase credential exchange)

---

### Cloud Firestore Collections

#### `/users/{uid}`

Stores profile and role information for every registered user.

```
users/
└── {uid}  (document ID = Firebase Auth UID)
    ├── name   : string   – display name
    ├── email  : string   – email address
    └── role   : string   – "admin" | "staff"
```

> **Google Sign-In users:** If a user signs in with Google for the first time, a Firestore document is automatically created with `role: "staff"`. An admin can later update their role manually.

---

#### `/tasks/{taskId}`

Stores all tasks created by admins.

```
tasks/
└── {taskId}  (auto-generated Firestore document ID)
    ├── title       : string    – task title
    ├── description : string    – task details
    ├── assignedTo  : string    – UID of the assigned staff member
    ├── status      : string    – "pending" | "inProgress" | "completed"
    ├── dueDate     : timestamp – task deadline
    ├── createdBy   : string    – UID of the admin who created the task
    └── createdAt   : timestamp – creation timestamp
```

---

#### `/activities/{activityId}`

Automatically written when a task status changes. Used as an audit log.

```
activities/
└── {activityId}  (auto-generated)
    ├── taskId    : string    – reference to the task
    ├── action    : string    – e.g. "Status changed to completed"
    ├── timestamp : timestamp – server timestamp
    └── userId    : string?   – optional UID of the acting user
```

---

#### `/instructions/{instructionId}`

Admin-published messages/instructions visible to the whole team.

```
instructions/
└── {instructionId}  (auto-generated)
    ├── title     : string    – instruction heading
    ├── message   : string    – full instruction body
    └── createdAt : timestamp – publication timestamp
```

---

## 🔐 Role Logic & Access Control

### Roles

| Role    | Enum Value       | Description                                                           |
| ------- | ---------------- | --------------------------------------------------------------------- |
| `admin` | `UserRole.admin` | Full access — can create, edit, delete tasks and publish instructions |
| `staff` | `UserRole.staff` | Limited access — can view assigned tasks and update their status      |

The role is stored as a plain string (`"admin"` or `"staff"`) in the Firestore `/users/{uid}` document and deserialized into the `UserRole` enum when the user is loaded.

---

### How Role is Determined

```
User signs in (Email or Google)
         │
         ▼
Firebase Auth returns UID
         │
         ▼
App reads /users/{uid} from Firestore
         │
         ├─── role == "admin"  →  UserRole.admin
         └─── role == "staff"  →  UserRole.staff
                                     (default for new Google users)
```

The `UserEntity` that flows through the app always carries the `role` field, so any widget or provider can branch behaviour based on it.

---

### Route-Level Guards (GoRouter)

The router in `lib/routes/router.dart` enforces role access via a `redirect` callback that runs on every navigation event:

```dart
redirect: (context, state) {
  final user = authAsync.value;
  final loc  = state.matchedLocation;

  // 1. Not logged in → always redirect to /login
  if (user == null) return loggingIn ? null : '/login';

  // 2. Logged in but on auth screens → redirect to correct dashboard
  if (loggingIn) {
    return user.role == UserRole.admin ? '/admin' : '/staff';
  }

  // 3. Admin trying to access /staff → redirect back to /admin
  if (user.role == UserRole.admin && loc.startsWith('/staff')) return '/admin';

  // 4. Staff trying to access /admin → redirect back to /staff
  if (user.role == UserRole.staff && loc.startsWith('/admin')) return '/staff';

  return null; // allow navigation
}
```

| Scenario                    | Result     |
| --------------------------- | ---------- |
| Unauthenticated → any route | → `/login` |
| Admin → login/signup page   | → `/admin` |
| Staff → login/signup page   | → `/staff` |
| Admin tries `/staff/*`      | → `/admin` |
| Staff tries `/admin/*`      | → `/staff` |

---

### Feature-Level Role Gating

In addition to route guards, individual UI features are gated by role:

- **Admin Dashboard** — shows all tasks, FAB to create new tasks, edit/delete buttons per task.
- **Staff Dashboard** — shows only tasks where `assignedTo == currentUser.uid`. Staff can update the status (`pending → inProgress → completed`) but cannot create, edit, or delete.
- **Instructions screen** — admins can write instructions; staff can only read them.
- **Activity log** — visible to admins as a full audit trail of status changes.

---

## 🔑 Authentication Flow

```
App Launch
    │
    ▼
Firebase.initializeApp()
    │
    ▼
authStateProvider (StreamProvider)
 watches Firebase Auth stream → looks up /users/{uid}
    │
    ├── UserEntity found  →  GoRouter redirects to role dashboard
    └── null              →  GoRouter keeps user on /login
```

### Sign-Up (Email + Password)

1. Screen validates form fields.
2. `AuthNotifier.signup()` calls `AuthRepository.signup()`.
3. Firebase Auth creates user → UID returned.
4. Repository writes `/users/{uid}` with `name`, `email`, `role`.
5. `authStateProvider` stream emits new user → router redirects.

### Login (Email + Password)

1. `AuthNotifier.login()` calls `AuthRepository.login()`.
2. Firebase Auth signs in → UID returned.
3. Repository fetches `/users/{uid}` to attach role.
4. `authStateProvider` emits user → router redirects.

### Google Sign-In

1. `AuthNotifier.signInWithGoogle()` triggers Google account picker.
2. Credentials exchanged for a Firebase credential.
3. Firebase Auth signs in → UID returned.
4. Repository checks if `/users/{uid}` exists:
   - **First time:** creates document with `role: staff`.
   - **Returning user:** reads existing role from Firestore.
5. `authStateProvider` emits user → router redirects.

### Logout

1. Calls `FirebaseAuth.signOut()`.
2. `authStateProvider` emits `null` → router redirects to `/login`.

---

## 🗺 Navigation & Routing

Routing is handled by **GoRouter** with a single `routerProvider` (Riverpod `Provider<GoRouter>`).

| Route                 | Screen                 | Access     |
| --------------------- | ---------------------- | ---------- |
| `/login`              | `LoginScreen`          | Public     |
| `/signup`             | `SignupScreen`         | Public     |
| `/admin`              | `AdminDashboard`       | Admin only |
| `/admin/tasks/create` | `CreateEditTaskScreen` | Admin only |
| `/admin/tasks/edit`   | `CreateEditTaskScreen` | Admin only |
| `/staff`              | `StaffDashboard`       | Staff only |

The router watches `authStateProvider`. When auth state changes (login/logout), GoRouter automatically re-evaluates the `redirect` callback and navigates accordingly — no manual `Navigator.push` needed.

---

## ✨ Features Overview

### Auth Feature

- Email/Password login & signup
- Google Sign-In
- Role selection during signup (Admin / Staff toggle)
- Persistent session via Firebase Auth stream

### Tasks Feature

- **Admin:** Create, edit, delete tasks. Assign to any staff by UID. Set due dates.
- **Staff:** View personal assigned tasks. Update task status.
- Real-time Firestore stream (`watchTasks` / `watchAssignedTasks`) keeps dashboards live.
- Task statuses: `pending` → `inProgress` → `completed`

### Activity Feature

- Auto-logged whenever a task status changes.
- Stores `taskId`, `action`, `timestamp`, and optional `userId`.
- Visible in the activity log screen (admin access).

### Instructions Feature

- Admins post titled messages to the team.
- Staff read the instruction feed on their dashboard.

---

## ⚡ State Management

All state is managed with **Riverpod**:

| Provider                 | Type                          | Purpose                                       |
| ------------------------ | ----------------------------- | --------------------------------------------- |
| `authRepositoryProvider` | `Provider`                    | Provides `AuthRepository` instance            |
| `authStateProvider`      | `StreamProvider<UserEntity?>` | Watches Firebase Auth stream + Firestore role |
| `authNotifierProvider`   | `AsyncNotifierProvider`       | Login / Signup / Google / Logout actions      |
| `routerProvider`         | `Provider<GoRouter>`          | GoRouter with reactive auth redirects         |

The `authStateProvider` is the central reactive source. The router, dashboards, and all auth-gated widgets consume it.

---

## ❌ Error Handling

The app uses `dartz` `Either<Failure, T>` for all repository calls:

```dart
// Repository returns:
Either<Failure, UserEntity>

// Caller folds the result:
result.fold(
  (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
  (user)    => state = AsyncValue.data(user),
);
```

### Failure Types

| Type            | When Used                                      |
| --------------- | ---------------------------------------------- |
| `AuthFailure`   | Firebase Auth errors, cancelled Google sign-in |
| `ServerFailure` | Firestore read/write errors                    |
| `CacheFailure`  | Local data retrieval errors                    |

Errors surface in the UI through `authState.hasError` checks and are displayed in a styled red error container on each screen.

---

## 🎨 Theme & Design System

Defined in `lib/core/theme/app_theme.dart` using **Material 3**.

| Token       | Value     | Usage                       |
| ----------- | --------- | --------------------------- |
| `primary`   | `#3D5AFE` | Buttons, AppBar, FAB, icons |
| `secondary` | `#00B0FF` | Accent elements             |
| `surface`   | `#F8F9FF` | Background, cards           |
| `error`     | `#D32F2F` | Error states                |

All screens use `flutter_screenutil` with a **360×690 design base** for responsive sizing (`.w`, `.h`, `.sp`, `.r` extensions).

---

## 🚀 Setup & Getting Started

### Prerequisites

- Flutter SDK `>=3.8.0 <4.0.0`
- Firebase project with **Authentication** and **Firestore** enabled
- Google Sign-In configured in Firebase Console

### 1. Clone & Install

```bash
git clone <repository-url>
cd tast_2
flutter pub get
```

### 2. Firebase Setup

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Email/Password** and **Google** in Firebase Auth → Sign-in Method
3. Add your Android/iOS app and download:
   - `google-services.json` → place in `android/app/`
   - `GoogleService-Info.plist` → place in `ios/Runner/`
4. Run `flutterfire configure` or replace `lib/firebase_options.dart`

### 3. Android – Google Sign-In SHA-1

```bash
# Debug keystore
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Add the SHA-1 fingerprint in Firebase Console → Project Settings → Your Android app.

### 4. iOS – Google Sign-In URL Scheme

In `ios/Runner/Info.plist`, add the `REVERSED_CLIENT_ID` from `GoogleService-Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>YOUR_REVERSED_CLIENT_ID</string>
    </array>
  </dict>
</array>
```

### 5. Run

```bash
flutter run
```

### 6. Code Generation (if modifying entities)

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 📄 Firestore Security Rules (Recommended)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Users can read their own profile; only they can write it
    match /users/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid;
    }

    // Tasks: admins have full access; staff can read and update status
    match /tasks/{taskId} {
      allow read: if request.auth != null;
      allow create, delete: if isAdmin();
      allow update: if isAdmin() || isStaff();
    }

    // Activities: authenticated users can create; admins can read all
    match /activities/{id} {
      allow read: if isAdmin();
      allow create: if request.auth != null;
    }

    // Instructions: admins write; everyone reads
    match /instructions/{id} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }

    function isAdmin() {
      return request.auth != null &&
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    function isStaff() {
      return request.auth != null &&
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'staff';
    }
  }
}
```

---

_Built with ❤️ using Flutter + Firebase Clean Architecture_
