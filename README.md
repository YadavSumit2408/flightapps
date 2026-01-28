✈️ Flight Booking App
A sleek, modern Flutter application built to demonstrate advanced UI/UX patterns, state management, and flight search logic. The app features a professional splash screen, dynamic trip-type selection, and persistent search history.

🚀 Features
Custom Animated Splash Screen: Hand-crafted animations using Flutter's AnimationController (no third-party packages).

Trip Types: Supports One Way, Roundtrip, and Multicity flight searches.

Dynamic UI: * Real-time passenger counters using StatefulBuilder.

Responsive layouts to prevent RenderFlex overflows.

Context-aware date pickers (Return date logic for Roundtrip).

Advanced Form Validation: Validates origin/destination parity and missing fields before searching.

Persistence: Search history is saved locally using SharedPreferences.

State Management: Powered by Provider for clean separation of business logic and UI.

Clean Routing: Centralized onGenerateRoute for scalable navigation.

🏗️ Project Architecture
The project follows a modular folder structure to ensure maintainability:

Plaintext

lib/
├── models/          # Data classes (Flight, Airport, SearchCriteria)
├── providers/       # State management logic (FlightProvider)
├── services/        # API calls and Local Storage (ApiService, StorageService)
├── views/           # Screens (Splash, Search, Results, Details)
├── widgets/         # Reusable UI components (SelectionTile, etc.)
└── routes/          # Centralized route navigation

🛠️ Setup Instructions
1. Prerequisites
Flutter SDK (v3.0.0 or higher)

Dart (v3.0.0 or higher)

An Android/iOS Emulator or physical device

2. Assets Configuration
Ensure your pubspec.yaml includes the following asset paths:

YAML

flutter:
  assets:
    - assets/airports.json
    - assets/flights.json
3. Installation
Bash

# Clone the repository
git clone https://github.com/YadavSumit2408/flightapps.git

# Navigate to the project folder
cd flightapp

# Install dependencies
flutter pub get

# Run the app
flutter run
🧩 Key Logic Highlights
Multicity Implementation
The app handles multiple flight legs using a List<Map<String, dynamic>> in the Provider, allowing users to add or remove cities dynamically while maintaining form validation across all segments.

Defensive JSON Parsing
To prevent Null is not a subtype of String errors, the app uses factory constructors with null-coalescing operators:

📄 License
This project is for educational/assessment purposes.