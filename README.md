# Family Tree App

A Flutter application for creating and managing family trees with a clean and intuitive user interface.

## Features

- User Authentication (Email/Password)
- Multi-step Registration Process
- Responsive UI with Modern Design
- Splash Screen with Animation
- Welcome Screen with Family Options
- MVVM Architecture
- Firebase Backend Integration

## Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK (latest stable version)
- Firebase Project with Authentication and Firestore enabled
- Android Studio / Xcode (for running on emulator/device)

## Setup Instructions

### 1. Clone the repository
```bash
git clone <repository-url>
cd iedeo_famly_tree1
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Add a new Android/iOS/Web app to your Firebase project
4. Download the configuration files:
   - Android: `google-services.json` (place in `android/app/`)
   - iOS: `GoogleService-Info.plist` (place in `ios/Runner/`)
   - Web: Firebase configuration object (add to `web/index.html`)

### 4. Enable Authentication Methods
In Firebase Console:
1. Go to Authentication > Sign-in method
2. Enable Email/Password authentication
3. (Optional) Enable Google Sign-In if you want to implement it

### 5. Set Up Firestore Database
1. Go to Firestore Database in Firebase Console
2. Create a new database in production mode
3. Set up security rules (use test mode for development)

### 6. Run the App
```bash
# For Android
flutter run -d <device-id>

# For iOS
flutter run -d <device-id>

# For Web
flutter run -d chrome
```

## Project Structure
```
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   └── repositories/
├── view_models/
├── views/
│   ├── auth/
│   ├── splash/
│   └── welcome/
└── widgets/
```

## Dependencies
- `firebase_core`: ^2.24.2
- `firebase_auth`: ^4.15.3
- `cloud_firestore`: ^4.13.6
- `provider`: ^6.1.1
- `google_fonts`: ^6.1.0
- `lottie`: ^2.7.0
- `intl_phone_field`: ^3.2.0
- `pin_code_fields`: ^8.0.1

## Contributing
1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details
