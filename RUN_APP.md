# Running ShopHub App

## Quick Start

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run on Web (Recommended for testing)
```bash
flutter run -d chrome
```

### 3. Run on Windows Desktop
```bash
flutter run -d windows
```

### 4. Run on Android (if you have an emulator)
```bash
flutter run -d android
```

## Available Platforms

- ✅ **Web** - Chrome, Edge browsers
- ✅ **Windows Desktop** - Native Windows app
- ✅ **Android** - Mobile devices and emulators
- ✅ **iOS** - Mobile devices and simulators (Mac only)

## Firebase Setup

1. **For Web**: Add your Firebase config to `web/firebase-config.js`
2. **For Android**: Add `google-services.json` to `android/app/`
3. **For iOS**: Add `GoogleService-Info.plist` to `ios/Runner/`

## Troubleshooting

### No Devices Found
If you see "No supported devices connected":
1. Enable web: `flutter config --enable-web`
2. Enable Windows: `flutter config --enable-windows-desktop`
3. Create platforms: `flutter create . --platforms=web,windows`

### Inspector Errors
The inspector errors you saw are normal when running on web/desktop. They don't affect the app functionality.

### Firebase Connection Issues
- Make sure you have a Firebase project set up
- Add your configuration files
- Enable Firestore in Firebase Console

## App Features

- 🏠 **Homepage** with banner carousel
- ⚡ **Flash Sale** with countdown timer
- 🔍 **Search** functionality
- 🛒 **Shopping Cart** with badges
- ❤️ **Wishlist** with notifications
- 📱 **Responsive Design** for all screen sizes

The app will work with or without Firebase - it includes fallback UI for when no data is available.
