# ShopHub - E-commerce Flutter App

A modern e-commerce mobile application built with Flutter, featuring a config-driven homepage with Firestore integration.

## Features

🏠 **Homepage Layout**
- Header with logo, notifications, and cart badges
- Search bar for product discovery
- Banner carousel with Firestore integration
- Flash sale section with countdown timer
- Categories grid
- Bottom navigation with badges

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Firestore Database
3. Add your Flutter app to the project
4. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
5. Place the files in the appropriate directories:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

**Note:** The Android build files have been updated with Firebase configuration. Make sure to replace the template `google-services.json` with your actual Firebase configuration file.

### 3. Firestore Collections

Create the following collections in your Firestore database:

#### Banners Collection
```json
{
  "title": "Welcome to ShopHub",
  "subtitle": "Discover amazing products at unbeatable prices",
  "imageUrl": "https://example.com/banner.jpg",
  "actionUrl": "/products",
  "order": 1,
  "isActive": true,
  "createdAt": "timestamp"
}
```

#### Flash Sale Collection
```json
{
  "name": "Wireless Headphones",
  "price": 99.0,
  "originalPrice": 149.0,
  "discount": 33,
  "imageUrl": "https://example.com/product.jpg",
  "category": "Electronics",
  "stock": 50,
  "isActive": true,
  "createdAt": "timestamp"
}
```

### 4. Sample Data

To populate your Firestore with sample data, you can use the `SampleData` class:

```dart
import 'package:your_app/utils/sample_data.dart';

// Call this in your app initialization
await SampleData.seedAllData();
```

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── screens/
│   └── home_page.dart       # Main homepage
├── widgets/
│   ├── banner_carousel.dart # Banner carousel component
│   ├── flash_sale_section.dart # Flash sale with countdown
│   └── bottom_navigation.dart # Bottom navigation bar
├── services/
│   └── firestore_service.dart # Firestore service layer
└── utils/
    └── sample_data.dart     # Sample data seeder
```

## Key Components

### Banner Carousel
- Fetches banners from Firestore `banners` collection
- Auto-play with 5-second intervals
- Page indicators
- Fallback to default banner if no data

### Flash Sale Section
- Real-time countdown timer
- Product grid with discount badges
- Fetches from Firestore `flash_sale` collection

### Bottom Navigation
- Home, Search, Wishlist, Profile tabs
- Badge indicators for notifications and cart
- Active state highlighting

## Customization

### Colors
The app uses a consistent color scheme:
- Primary Blue: `#0A58CA`
- Orange Accent: `#FF6B35`
- Red Accent: `#E74C3C`

### Firestore Rules
Make sure your Firestore security rules allow read access:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Dependencies

- `firebase_core`: Firebase initialization
- `cloud_firestore`: Firestore database
- `carousel_slider`: Banner carousel
- `cached_network_image`: Image caching
- `provider`: State management (optional)

## Next Steps

1. Implement product detail pages
2. Add shopping cart functionality
3. Implement user authentication
4. Add search functionality
5. Create admin panel for content management
