# Recipe Finder App 🍳

A Flutter recipe finder application that allows users to browse, explore, and save their favorite recipes.

## Features

- **Onboarding** - Introduction screens for first-time users
- **Home Screen** - Browse popular meals, random meal suggestions, and categories
- **Explore Screen** - Filter meals by category with interactive chips
- **Meal Detail** - View full recipe with ingredients, instructions, and links
- **Favorites** - Save and manage favorite recipes locally

## Tech Stack

- **Flutter** - UI Framework
- **Riverpod** - State Management
- **Dio** - HTTP Client
- **Hive** - Local Storage
- **Cached Network Image** - Image Caching

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Root widget
├── core/
│   ├── constants/            # API and app constants
│   └── theme/                # Colors, typography, spacing
├── data/
│   ├── datasources/          # API and local storage
│   ├── models/               # Data models
│   └── repositories/         # Repository layer
├── providers/                # Riverpod providers
└── presentation/
    ├── navigation/           # Bottom navigation
    ├── screens/              # App screens
    └── widgets/              # Reusable components
```

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

3. **Build for Android:**
   ```bash
   flutter build apk
   ```

## API Configuration

The app uses a JSON Server API. Configure your GUID in:
`lib/core/constants/api_constants.dart`

```dart
static const String userGuid = 'YOUR-GUID-HERE';
```

## Dependencies

```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  dio: ^5.4.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  smooth_page_indicator: ^1.1.0
  shared_preferences: ^2.2.2
```


