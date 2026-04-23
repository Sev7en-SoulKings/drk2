# DRK - Report Management System

A Flutter application for role-based report management with Firebase backend.

## Features

### Phase 1 - Project Setup ✅
- Flutter project with null safety enabled
- Android & iOS configuration
- All required dependencies configured

### Phase 2 - Architecture ✅
- Clean Architecture implementation
  - **Domain Layer**: Entities, Use Cases, Repository Interfaces
  - **Data Layer**: Firebase implementations, Data Sources
  - **Presentation Layer**: UI, State Management (Riverpod)

### Phase 3 - Authentication & Roles ✅
- Firebase Authentication
- Three user roles:
  - **Employee**: Can create and view their own reports
  - **Manager**: Can review, approve/reject reports, add comments
  - **Higher**: Can view all reports and add manager-only comments
- Role stored in Firestore
- Role-based access control in UI and Firestore Security Rules

### Phase 4 - Navigation ✅
- go_router implementation
- All routes configured:
  - `/role-select` - Role selection page
  - `/login` - Login page
  - `/signup` - Sign up page
  - `/employee/home` - Employee dashboard
  - `/employee/report/new` - Create new report
  - `/reports` - All reports list
  - `/manager/dashboard` - Manager dashboard
  - `/higher/dashboard` - Higher dashboard
- Role-based route guards

### Phase 5 - Employee Features ✅
- Profile card display
- Create new reports
- View own reports (30-day limit)
- Form validation and error handling

### Phase 6 - Manager Features ✅
- Review all reports
- Approve/Reject reports with comments
- Email rejection notifications (structure ready)
- Dashboard with analytics and charts

### Phase 7 - Higher Ones Features ✅
- View all reports
- Dashboard with analytics
- Add comments (can mark as manager-only)

### Phase 8 - UI & Polish ✅
- Dark theme (default)
- Green accent colors
- Animations (fade-in transitions)
- Loading states
- Error states
- Responsive layouts

### Phase 9 - Testing ✅
- Form validation tests
- Entity tests
- Role conversion tests

## Setup Instructions

### 1. Firebase Configuration

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password)
3. Create Firestore database
4. Add your Firebase configuration:
   - **Android**: Add `google-services.json` to `android/app/`
   - **iOS**: Add `GoogleService-Info.plist` to `ios/Runner/`

### 2. Firestore Security Rules

Deploy the security rules from `firestore.rules` to your Firestore database.

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── constants/     # App constants
│   ├── router/        # Navigation setup
│   └── theme/         # Theme configuration
├── data/
│   ├── datasources/   # Firebase data sources
│   └── repositories/  # Repository implementations
├── domain/
│   ├── entities/      # Domain models
│   ├── repositories/  # Repository interfaces
│   └── usecases/      # Business logic
└── presentation/
    ├── pages/         # UI pages
    ├── providers/     # Riverpod providers
    └── widgets/       # Reusable widgets
```

## Dependencies

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_storage` - File storage
- `flutter_riverpod` - State management
- `go_router` - Navigation
- `intl` - Internationalization
- `fl_chart` - Charts
- `mailer` - Email functionality

## Testing

Run tests with:
```bash
flutter test
```

## Notes

- Email functionality requires SMTP server configuration (see `report_detail_dialog.dart`)
- Firestore indexes may need to be created for complex queries
- The app defaults to dark theme

## License

This project is for educational purposes.
