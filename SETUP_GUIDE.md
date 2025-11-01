# Setup Guide

This guide will help you set up and run the code generation for this project.

## Prerequisites

Make sure you have installed all dependencies:

```bash
flutter pub get
```

## Code Generation

This project uses several code generation tools. You need to run the build_runner to generate the necessary files.

### Generate all files at once:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:
- Dependency injection files (`injection.config.dart`)
- Retrofit API service files (`api_service.g.dart`)
- JSON serialization files (`*.g.dart` for models)
- Drift database files (`app_database.g.dart`)

### Watch mode (for development):

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

This will continuously watch for changes and regenerate files automatically.

### Clean build (if you encounter issues):

```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── app/                               # App-level configuration
│   ├── app.dart                       # Main app widget
│   └── routes/                        # Routing configuration
├── core/                              # Core functionality
│   ├── constants/                     # App constants
│   │   ├── api_constants.dart         # API endpoints
│   │   └── app_constants.dart         # General constants
│   ├── di/                            # Dependency Injection
│   │   └── injection.dart             # DI configuration
│   ├── network/                       # Network layer
│   │   ├── dio_client.dart            # Dio configuration
│   │   ├── api_result.dart            # Result wrapper
│   │   └── network_exception_handler.dart
│   ├── database/                      # Local database
│   │   ├── app_database.dart          # Database configuration
│   │   └── tables/                    # Table definitions
│   └── utils/                         # Utility functions
├── common/                            # Shared across features
│   ├── data/                          # Data layer
│   │   ├── data_sources/              # Data sources
│   │   │   ├── remote/                # Remote API
│   │   │   │   └── api_service.dart
│   │   │   └── local/                 # Local database
│   │   │       └── local_data_source.dart
│   │   ├── models/                    # Data models
│   │   │   └── example_model.dart
│   │   └── repositories/              # Repository implementations
│   │       └── example_repository_impl.dart
│   ├── domain/                        # Domain layer
│   │   ├── repositories/              # Repository interfaces
│   │   │   └── example_repository.dart
│   │   └── use_cases/                 # Business logic
│   │       └── example_use_case.dart
│   └── presentation/                  # Presentation layer
└── features/                          # Feature modules
    └── products/                      # Example feature
```

## Next Steps

1. **Run code generation** (see commands above)

2. **Update API Service** (`lib/common/data/data_sources/remote/api_service.dart`):
   - Uncomment and modify example endpoints
   - Add your own API endpoints

3. **Create Models** (`lib/common/data/models/`):
   - Create model classes with `@JsonSerializable()` annotation
   - Run build_runner to generate `.g.dart` files

4. **Define Database Tables** (`lib/core/database/tables/`):
   - Create table classes extending Drift's `Table` class
   - Add tables to `app_database.dart`
   - Run build_runner to generate database code

5. **Implement Repositories**:
   - Define repository interfaces in `domain/repositories/`
   - Implement them in `data/repositories/`
   - Use `@Injectable(as: InterfaceType)` annotation

6. **Create Use Cases**:
   - Implement business logic in `domain/use_cases/`
   - Inject repositories via constructor

7. **Build UI with BLoC**:
   - Create BLoC/Cubit classes in feature's presentation layer
   - Inject use cases into BLoC/Cubit
   - Build UI screens

## Common Commands

```bash
# Get dependencies
flutter pub get

# Run code generation
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for changes (development)
flutter pub run build_runner watch --delete-conflicting-outputs

# Clean generated files
flutter pub run build_runner clean

# Run the app
flutter run

# Run tests
flutter test

# Build for release
flutter build apk --release
flutter build ios --release
```

## Troubleshooting

### Build runner issues
If you encounter issues with code generation:
1. Clean the project: `flutter clean`
2. Get dependencies: `flutter pub get`
3. Clean build runner: `flutter pub run build_runner clean`
4. Run generation: `flutter pub run build_runner build --delete-conflicting-outputs`

### Dependency injection issues
Make sure all classes that need to be injected are annotated with:
- `@injectable` for classes
- `@lazySingleton` for singletons
- `@module` for modules providing dependencies

### Database migration issues
When changing database schema:
1. Increment `schemaVersion` in `app_database.dart`
2. Add migration logic in `onUpgrade` method
3. Run build_runner to regenerate database files
