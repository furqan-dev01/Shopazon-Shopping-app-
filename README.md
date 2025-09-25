# Shopazon

A Flutter e-commerce sample app featuring Firebase Auth/Firestore, config-driven home sections, search, cart with local persistence, wishlist, and light/dark themes.

## Features
- Config-driven home screen sections from Firestore (`config/homepage`)
- Search with client-side filters and product detail navigation
- Cart with quantity badge synced via local storage (`shared_preferences`)
- Wishlist, profile, and persistent bottom navigation (via `IndexedStack`)
- Dark mode support controlled by remote config
- App icons generated from `assets/logo.png`

## Prerequisites
- Flutter SDK installed and on PATH
- Firebase project (Firestore + Auth) configured
- Dart SDK compatible with `sdk: ^3.6.0`

## Getting Started
1. Install dependencies:
```bash
flutter pub get
```

2. Configure Firebase:
- Add your Firebase config files:
  - Android: `android/app/google-services.json`
  - iOS: `ios/Runner/GoogleService-Info.plist`
  - Web: add the Firebase config snippet in `web/index.html`
- Ensure Firestore rules and collections match those referenced in code (see Collections below).

3. Run the app:
```bash
flutter run
```

## Collections (Firestore)
- products
- banners
- flash_sale
- categories (with `subcategories` subcollection)
- config/homepage (document)
- config/flash (document)

Example `config/homepage` document:
```json
{
  "themeMode": "light",
  "sections": [
    { "type": "banner", "params": {} },
    { "type": "flash_sale", "params": {} },
    { "type": "categories", "params": {} },
    { "type": "recently_visited", "params": {} }
  ]
}
```
Fallback legacy:
```json
{ "darkMode": false }
```
- Supported theme fields:
  - `themeMode`: `"light" | "dark" | "system"`
  - or boolean `darkMode` (legacy)

## Dark Mode
Theme is driven from Firestore `config/homepage` in `main.dart`:
- If `themeMode` is set, app uses it
- Else if `darkMode == true`, dark mode is enabled
- Otherwise, light mode

## Bottom Navigation
- Persistent bottom bar via `IndexedStack` in `HomePage`
- Indices:
  - 0: Home (header + search bar + sections)
  - 1: Wishlist
  - 2: Profile

## Search & Product Details
- Search results open product detail with the current filtered ID list and tapped index
- Product detail slider allows swiping among those results

## Cart
- Stored locally (`shared_preferences`) via `CartService`
- Cart icon badge shows live total quantity using `CartService.changes`
- Quantity adjustments update totals in `CartPage`

## App Icons
The project uses `flutter_launcher_icons` and `assets/logo.png` as the source image.
- Ensure `assets/logo.png` exists
- Generate icons:
```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

## Project Structure (partial)
```
lib/
  main.dart
  constants/
  models/
  services/
    cart_service.dart
    firestore_service.dart
  screens/
    home_page.dart
    search_page.dart
    cart_page.dart
    product_detail_page.dart
  widgets/
```

## Troubleshooting
- If icons generation fails with a pubspec error, ensure `flutter_launcher_icons` is under `dev_dependencies` and its top-level config block `flutter_launcher_icons:` is not nested under `flutter:`.
- If theme changes don't reflect, verify `config/homepage` document and that the app can read Firestore.
- If search doesn’t navigate, confirm the `/product` route is registered in `main.dart` and that product IDs exist.

## Scripts
- Format: `dart format .`
- Analyze: `flutter analyze`

## License
MIT (or your preferred license)
