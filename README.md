# Budy App

Budy is a Flutter application with Android support.
Working along with the backend to provide a simple way for users to monitor their plants and share their thoughts! 

## Requirements

Before you begin, make sure you have the following installed:

- [Flutter](https://docs.flutter.dev/get-started/install)  
- [Android Studio](https://developer.android.com/studio)  

---

## Getting Started

Follow the steps below to set up and run the project:

### 1. Clone the Repository
```bash
git clone https://github.com/budy-pdg/budy-app.git
cd budy-app
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the App
When running the app, pass in your backend URL with a Dart define:
```bash
flutter run --dart-define=API_BASE_URL=https://your-backend-url.com
```
Or configure Run/Debug Configurations in Android Studio to include (recommended):
```bash
--dart-define=API_BASE_URL=https://your-backend-url.com
```

### 4. Run on Emulator or Device
- Start an Android Emulator in Android Studio  
- Or connect a physical device via USB  
- Then hit **Run ▶️** in Android Studio  


## Testing
You can also run tests with:
```bash
flutter test
```


## Continuous Integration & Releases

This repository includes a **GitHub Actions workflow** that automatically builds and publishes releases whenever code is merged into the `main` branch:

- ✅ Builds Android APK (`flutter build apk --release`)  
- ✅ Builds iOS IPA (`flutter build ios --release --no-codesign`) on macOS runners  
- ✅ Generates a unique version tag (based on timestamp)  
- ✅ Uploads release artifacts to the [GitHub Releases](https://github.com/budy-pdg/budy-app/releases) page  

This means you **don’t need to build artifacts manually** — just merge into `main`, and a release will be generated automatically.

---

## Contributing

1. Create a feature branch:  
```bash
git checkout -b feature/my-feature
```

2. Commit your changes and push:
```bash
git commit -m "Add my feature"
git push origin feature/my-feature
```

3. Open a Pull Request against the dev branch.
4. Once reviewed and merged into dev, changes will eventually be merged into main.
5. When code reaches main, a release will be created automatically by GitHub Actions.

# Project Structure


## 🌐 Overview

```
src/
├── app/ # Global bootstrap & configuration
├── core/ # Cross-cutting modules (network, shell, common widgets, global domain)
├── features/ # Feature modules (feature-first)
└── main.dart # Main entrypoint
```

## App Layer (`src/app/`)

Contains everything related to **app startup** and **global configuration**.

- `app.dart` → app entrypoint (`MaterialApp.router`).
- `app_config.dart` → constants and configuration (e.g., API base URL).
- `app_services.dart` → dependency injection, singletons.
- `app_theme.dart` → global theme definition.
- `theme_mode_provider.dart` → light/dark mode management.
- `navigation/` → global route configuration.

## Core Layer (`src/core/`)

**Cross-cutting layer** reusable across all features.  
⚠️ Does **not contain any feature-specific business logic**.

- `domain/` → global entities or enums (e.g., `User`).
- `network/` → HTTP client, interceptors, JSON serialization.
- `shell/` → global layout (top/bottom navigation bars).
- `widgets/` → generic UI components (buttons, cards, loaders, etc.).

## Features Layer (`src/features/`)

Each **feature** lives in its own folder.

```
features/
└── feature_name/
├── data/ # Data access
│ ├── dto/ # Data Transfer Objects (JSON ↔ Dart)
│ ├── sources/ # Remote/local data sources
│ └── xxx_impl.dart # Repository implementations
│
├── domain/ # Business logic
│ ├── entities/ # Entities (e.g., Plant, Snapshot)
│ ├── enums/ # Feature-specific enums
│ └── repository/ # Repository interfaces
│
└── presentation/ # UI & state
├── pages/ # Full pages/screens
├── widgets/ # UI components specific to the feature
└── providers/ # State management (Riverpod, Bloc, etc.)
```

### Current Features
- **auth/** → login, signup, user management.  
- **community/** → social feed, posts, interactions.  
- **garden/** → plant management (list, details, stats).  
- **incident/** → incident management.  
- **messages/** → internal messaging.  
- **plantState/** → plant state/tracking (measurements, history).  
- **settings/** → user preferences.

## Tests (`/test/`)

- `test.dart` → entrypoint for unit and widget tests.  
- Ideally, the structure **mirrors** the features for maintainability.
## ⚙️ Data Flow

```
UI (presentation)
↓
Repository (interface domain)
↓
RepositoryImpl (data)
↓
DataSource (remote/local)
↓
ApiClient / DB / Cache
```

- **UI** → only uses **repositories (interfaces)**.  
- **RepositoryImpl** → transforms **DTOs → business entities**.  
- **DataSources** → handle API/DB calls.  
- **DTOs** → represent the Swagger JSON, should not leave `data/`.

---

## Key Rules

- `app/` = startup, global config, routing.  
- `core/` = cross-cutting utilities, no business logic.  
- `features/` = organized by functional domain (`data/domain/presentation`).  
- `tests/` = mirror the features for reliability.   


