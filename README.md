# Expense Tracker App

A modern, feature-rich expense tracking application built with Flutter following clean architecture principles.

## Features

### 🏠 Home Screen
- Beautiful gradient summary card showing total expenses and count
- Interactive expense list with swipe actions (edit/delete)
- Smart search functionality to find expenses quickly
- Multiple filter options: All, Today, This Week, This Month
- Category-based filtering
- Empty state with helpful guidance

### ➕ Add/Edit Expense Screen
- Comprehensive form with validation
- Fields:
  - Title (required)
  - Amount (required)
  - Category selection with icons (9 categories)
  - Date picker
  - Payment method (optional)
  - Description (optional)
- Real-time form validation

### 🎨 Theme Support
- Light theme with clean, modern design
- Dark theme optimized for low-light environments
- System theme that follows device settings
- Theme preference saved persistently
- Settings screen to switch themes

### 📊 Categories
- 🍔 Food & Dining
- 🚗 Transportation
- 🛍️ Shopping
- 🎬 Entertainment
- 💪 Health & Fitness
- 💳 Bills & Utilities
- 📚 Education
- ✈️ Travel
- 📌 Other

## Technical Stack

### State Management
- **flutter_bloc** (^8.1.6) - Business logic component pattern
- **Cubit** for simple state management
- **equatable** (^2.0.5) - Value equality

### Local Storage
- **hive_ce** (^2.6.0) - Fast, lightweight NoSQL database
- **hive_ce_flutter** (^2.1.0) - Flutter integration
- **Encrypted storage** for sensitive data
- **shared_preferences** (^2.3.3) - Theme persistence

### Architecture
- **Clean Architecture** following Flutter's official recommendations
- **Domain layer** - Business logic and entities
- **Data layer** - Data sources and repositories
- **Presentation layer** - UI, BLoC, and widgets

### UI/UX
- **Material Design 3** with custom theme
- **google_fonts** (^6.2.1) - Inter font family
- **flutter_slidable** (^3.1.1) - Swipe actions
- **Gradient cards** and modern color palette
- **Responsive design**

## Project Structure

```
lib/
├── core/
│   ├── constants/      # App-wide constants
│   ├── theme/          # Theme configuration
│   └── utils/          # Utility functions
├── data/
│   ├── datasources/    # Local data source (Hive)
│   └── repositories/   # Repository implementations
├── domain/
│   ├── models/         # Domain models
│   └── repositories/   # Repository interfaces
└── features/
    ├── expenses/
    │   ├── bloc/       # Expense Cubit and States
    │   ├── screens/    # Home, Add/Edit screens
    │   └── widgets/    # Reusable widgets
    └── theme/
        └── bloc/       # Theme Cubit and States
```

## Getting Started

### Prerequisites
- Flutter SDK (^3.10.4)
- Dart SDK (^3.10.4)

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd expenses_tracker_app
```

2. Install dependencies
```bash
flutter pub get
```

3. Generate Hive adapters
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. Run the app
```bash
flutter run
```

## Build & Deploy

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Features in Detail

### Expense Management
- **CRUD Operations**: Create, Read, Update, Delete expenses
- **Persistent Storage**: All data saved locally with Hive
- **Data Encryption**: Secure storage of sensitive information

### Filtering & Search
- **Date-based Filters**: Today, This Week, This Month
- **Category Filters**: Filter by specific expense categories
- **Search**: Real-time search across title and description
- **Combined Filters**: Use multiple filters simultaneously

### Theme System
- **Three modes**: Light, Dark, System
- **Persistent**: Theme preference saved across app restarts
- **System Integration**: Automatically follows device theme when set to system
- **Smooth Transitions**: Animated theme changes

### UI/UX Highlights
- **Modern Color Scheme**: Indigo/Purple gradient theme
- **Google Fonts**: Inter font for better readability
- **Swipe Actions**: Quick edit/delete with Slidable
- **Validation**: Real-time form validation with helpful errors
- **Empty States**: Friendly messages when no data exists
- **Relative Dates**: "Today", "Yesterday", day names for recent dates
- **Currency Formatting**: Proper dollar amount formatting
- **Icons**: Emoji icons for categories for better visual recognition

## Dependencies

```yaml
dependencies:
  flutter_bloc: ^8.1.6          # State management
  equatable: ^2.0.5             # Value equality
  hive_ce: ^2.6.0               # Local database
  hive_ce_flutter: ^2.1.0       # Flutter integration
  shared_preferences: ^2.3.3    # Simple persistence
  encrypt: ^5.0.3               # Data encryption
  intl: ^0.19.0                 # Internationalization
  uuid: ^4.5.1                  # Unique IDs
  google_fonts: ^6.2.1          # Custom fonts
  flutter_slidable: ^3.1.1      # Swipe actions

dev_dependencies:
  build_runner: ^2.4.13         # Code generation
  hive_ce_generator: ^1.6.0     # Hive adapters
  flutter_lints: ^6.0.0         # Linting rules
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

Built with ❤️ using Flutter

---

**Note**: This app demonstrates best practices in Flutter development including:
- Clean Architecture
- BLoC/Cubit pattern for state management
- Type-safe local storage with Hive
- Material Design 3
- Responsive UI
- Comprehensive form validation
- Theme management
- Code organization and structure
