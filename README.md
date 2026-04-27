# 📚 Scholarly — AI Study Assistant (Flutter UI)

A beautiful, production-ready Flutter UI kit for an AI-powered study assistant app.

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary Color | `#50662B` (Olive Green) |
| Background | `#FBF9F2` (Warm Cream) |
| Headline Font | **Manrope** |
| Body Font | **Plus Jakarta Sans** |
| Design Language | Material You (M3) |

---

## 📱 Screens Included

| Screen | File |
|--------|------|
| Splash Screen | `screens/splash_screen.dart` |
| Onboarding | `screens/onboarding_screen.dart` |
| Login | `screens/login_screen.dart` |
| Forgot Password | `screens/forgot_password_screen.dart` |
| OTP Verification | `screens/verification_screen.dart` |
| Home Dashboard | `screens/home_screen.dart` |
| AI Chat | `screens/chat_screen.dart` |
| Library | `screens/library_screen.dart` |
| Study Planner | `screens/study_planner_screen.dart` |
| Notifications | `screens/notifications_screen.dart` |
| User Profile | `screens/profile_screen.dart` |
| Settings | `screens/settings_screen.dart` |
| Voice Interaction | `screens/voice_interaction_screen.dart` |
| Error State | `screens/error_state_screen.dart` |

---

## 🚀 Getting Started

### 1. Install Flutter
Follow the official guide: https://docs.flutter.dev/get-started/install

### 2. Download Fonts
Download these fonts from Google Fonts and place them in `assets/fonts/`:

- **Manrope**: https://fonts.google.com/specimen/Manrope
  - `Manrope-Regular.ttf`, `Manrope-Medium.ttf`, `Manrope-SemiBold.ttf`, `Manrope-Bold.ttf`, `Manrope-ExtraBold.ttf`

- **Plus Jakarta Sans**: https://fonts.google.com/specimen/Plus+Jakarta+Sans
  - `PlusJakartaSans-Regular.ttf`, `PlusJakartaSans-Medium.ttf`, `PlusJakartaSans-SemiBold.ttf`, `PlusJakartaSans-Bold.ttf`, `PlusJakartaSans-ExtraBold.ttf`

### 3. Create Assets Folder
```
mkdir -p assets/fonts
```
Place all font files inside `assets/fonts/`.

### 4. Run the App
```bash
flutter pub get
flutter run
```

To connect the UI to the FastAPI backend, pass the backend URL with
`--dart-define=API_BASE_URL=...`.

Examples:
```bash
# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# iOS simulator / desktop / web
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

---

## 📁 Project Structure

```
scholarly/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── theme/
│   │   └── app_theme.dart                 # Colors & typography
│   └── screens/
│       ├── splash_screen.dart
│       ├── onboarding_screen.dart
│       ├── login_screen.dart
│       ├── forgot_password_screen.dart
│       ├── verification_screen.dart
│       ├── home_screen.dart
│       ├── chat_screen.dart
│       ├── library_screen.dart
│       ├── study_planner_screen.dart
│       ├── notifications_screen.dart
│       ├── profile_screen.dart
│       ├── settings_screen.dart
│       ├── voice_interaction_screen.dart
│       └── error_state_screen.dart
├── assets/
│   └── fonts/                             # Add font files here
└── pubspec.yaml
```

---

## ✨ Key Features

- **Animated Splash Screen** with logo scale + fade animation
- **AI Chat Interface** with typing indicators and quick commands
- **Study Planner** with weekly calendar and AI recommendations
- **Voice Interaction** with animated waveform
- **Library** with tabs, search, and document management
- **Profile & Settings** with full customization UI
- **Smooth navigation** with bottom nav bar
- **Custom color system** based on Material You tokens

---

## 🛠 Built With

- Flutter 3.x
- Dart 3.x
- Material Design 3 (Material You)
- Custom animations (no extra packages needed)

---

*Generated from original HTML/CSS design system — Scholarly v1.0*
