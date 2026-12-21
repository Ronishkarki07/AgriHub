# AgriHub Nepal - Mobile App

A Flutter mobile application connecting farmers directly with consumers in Nepal.

## Features

### Completed
- ✅ Splash Screen with branded design
- ✅ Onboarding flow (3 screens)
  - Direct from farms messaging
  - Support for local farmers
  - Fresh delivery service

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── constants/
│   └── colors.dart          # App color palette
└── screens/
    ├── splash_screen.dart   # Initial loading screen
    └── onboarding_screen.dart # Onboarding carousel

assets/
└── images/                  # Onboarding illustrations
```

## Design System

### Colors
- **Primary Green**: `#2D7A4F` - Main brand color
- **Primary Green Dark**: `#236A43` - Gradient variant
- **Secondary Green**: `#8BC34A` - Accent and icons
- **Accent Yellow**: `#FFD54F` - Highlights and borders
- **Text Primary**: `#1A1A1A` - Headings
- **Text Secondary**: `#666666` - Body text

### Typography
- Primary Font: Inter (system default)
- Headings: 26px, Bold (700)
- Body: 15px, Regular (400)
- Buttons: 16px, Semi-bold (600)

## Setup Instructions

### Prerequisites
- Flutter SDK 3.14.3 or higher
- Dart SDK 3.14.3 or higher
- Android Studio / Xcode for mobile development

### Installation

1. Clone the repository
```bash
cd mobileapp
```

2. Install dependencies
```bash
flutter pub get
```

3. Add onboarding images (optional)
Place images in `assets/images/`:
- `onboarding1.png` - Farmers exchanging produce
- `onboarding2.png` - Community support
- `onboarding3.png` - Delivery service

4. Run the app
```bash
flutter run
```

## Screens Overview

### 1. Splash Screen
- Green gradient background
- AgriHub logo with custom icon
- App tagline and description
- Auto-navigates to onboarding after 3 seconds

### 2. Onboarding Screens
- **Page 1**: "Buy Fresh Produce Directly from Farmers"
  - Highlights direct farm-to-consumer model
  - Clear NPR pricing, zero middlemen
  
- **Page 2**: "Support Local Farmers Build Communities"
  - Emphasizes farmer support
  - Community building message
  
- **Page 3**: "Fresh Delivery To Your Doorstep"
  - Delivery convenience
  - Quality guarantee

Features:
- Swipe navigation between pages
- Page indicators
- Skip button in header
- Next/Get Started button

## Development

### Running in Debug Mode
```bash
flutter run
```

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Customization

### Changing Colors
Edit `lib/constants/colors.dart`:
```dart
static const Color primaryGreen = Color(0xFF2D7A4F);
```

### Modifying Splash Duration
In `lib/screens/splash_screen.dart`:
```dart
await Future.delayed(const Duration(seconds: 3)); // Change duration
```

### Adding More Onboarding Pages
In `lib/screens/onboarding_screen.dart`, add to the `_pages` list:
```dart
OnboardingPage(
  title: 'Your Title',
  description: 'Your description',
  tagline: 'Your tagline',
  imageAsset: 'assets/images/your_image.png',
),
```

## Next Steps

- [ ] Add authentication screens (Login/Register)
- [ ] Implement home screen with product listings
- [ ] Create farmer profile pages
- [ ] Add shopping cart functionality
- [ ] Integrate payment gateway
- [ ] Implement order tracking
- [ ] Add user profile management

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0
  cupertino_icons: ^1.0.8
```

## License

Copyright © 2024 AgriHub Nepal. All rights reserved.
