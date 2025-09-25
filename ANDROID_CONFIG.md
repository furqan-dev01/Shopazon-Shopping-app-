# Android Configuration for ShopHub

## Fixed Issues

### ✅ minSdk Version Compatibility
**Problem**: Firebase Firestore requires minSdk 23, but project was set to 21
**Solution**: Updated `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdk = 23  // Changed from flutter.minSdkVersion
    targetSdk = flutter.targetSdkVersion
    // ... other config
}
```

### ✅ Internet Permissions
**Problem**: Firebase needs internet access
**Solution**: Added permissions to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## Firebase Configuration

### Android Setup
1. **Get google-services.json** from Firebase Console
2. **Place in**: `android/app/google-services.json`
3. **Build files already configured** with Firebase dependencies

### Build Configuration
- ✅ Google Services plugin: `4.4.3`
- ✅ Firebase BOM: `34.3.0`
- ✅ Firebase Analytics
- ✅ Firebase Firestore
- ✅ minSdk: 23 (compatible with Firebase)

## Testing

### Run on Web (Recommended)
```bash
flutter run -d chrome
```

### Run on Android
```bash
flutter run -d android
```

### Build APK
```bash
flutter build apk --release
```

## Requirements

- **Android SDK**: 23+ (Android 6.0+)
- **Target SDK**: Latest available
- **Firebase**: Project configured with Firestore enabled
- **Permissions**: Internet and network state access

## Troubleshooting

### Build Errors
- Ensure minSdk is 23 or higher
- Check Firebase configuration files are in place
- Verify internet permissions are added

### Firebase Connection
- Add `google-services.json` to `android/app/`
- Enable Firestore in Firebase Console
- Check Firebase project settings

The app is now fully compatible with Firebase Firestore and should build successfully on Android!
