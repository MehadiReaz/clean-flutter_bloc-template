# Clean Flutter BLoC Template

A Production-Ready Flutter project template with Clean Architecture, featuring:
- **State Management**: BLoC pattern with flutter_bloc
- **Dependency Injection**: GetIt + Injectable
- **API Calls**: Retrofit + Dio
- **Local Caching**: Drift (SQLite)
- **Navigation**: GoRouter
- **Code Generation**: Build Runner

## Features

✅ Clean Architecture (Presentation, Domain, Data layers)  
✅ Dependency Injection with GetIt & Injectable  
✅ Type-safe API calls with Retrofit  
✅ Robust error handling with ApiResult pattern  
✅ Local database with Drift  
✅ BLoC state management  
✅ Comprehensive logging  
✅ Code generation ready  
✅ Scalable project structure  

## Quick Start

### 1. Clone or use this template

```bash
git clone <your-repo-url>
cd clean_flutter_bloc_template
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

```bash
flutter run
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
│   ├── di/                            # Dependency Injection setup
│   ├── network/                       # Network layer (Dio, ApiResult)
│   ├── database/                      # Database setup (Drift)
│   └── utils/                         # Utility functions
├── common/                            # Shared across features
│   ├── data/                          # Data layer
│   │   ├── data_sources/              # Remote & Local data sources
│   │   ├── models/                    # Data models
│   │   └── repositories/              # Repository implementations
│   ├── domain/                        # Domain layer
│   │   ├── repositories/              # Repository interfaces
│   │   └── use_cases/                 # Business logic
│   └── presentation/                  # Shared UI components
└── features/                          # Feature modules
    └── [feature_name]/                # Each feature follows clean architecture
        ├── data/
        ├── domain/
        └── presentation/
```

## Documentation

- **[SETUP_GUIDE.md](SETUP_GUIDE.md)** - Complete setup instructions and commands
- **[EXAMPLE_IMPLEMENTATION.md](EXAMPLE_IMPLEMENTATION.md)** - Step-by-step feature implementation
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Quick reference for common patterns and APIs

## Tech Stack

| Category | Library | Purpose |
|----------|---------|---------|
| State Management | flutter_bloc | BLoC pattern implementation |
| Dependency Injection | get_it, injectable | Service locator & DI |
| Networking | retrofit, dio | Type-safe HTTP client |
| Local Database | drift | SQLite wrapper |
| Serialization | json_annotation | JSON serialization |
| Navigation | go_router | Declarative routing |
| Code Generation | build_runner | Generate boilerplate code |
| Logging | logger | Pretty console logging |

## Code Generation

This project uses code generation for:
- Dependency injection (`injection.config.dart`)
- API services (`*.g.dart` for Retrofit)
- JSON serialization (`*.g.dart` for models)
- Database (`app_database.g.dart`)

**Always run after changes:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**During development (watches for changes):**
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Architecture Layers

### 1. Presentation Layer
- UI components (Screens, Widgets)
- BLoC/Cubit for state management
- Depends only on Domain layer

### 2. Domain Layer
- Use Cases (business logic)
- Repository interfaces
- Pure Dart, no Flutter dependencies

### 3. Data Layer
- Repository implementations
- Data sources (Remote API, Local DB)
- Data models with JSON serialization

## Example Usage

### Define a Model
```dart
@JsonSerializable()
class User extends Equatable {
  final int id;
  final String name;
  
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
```

### Create API Service
```dart
@RestApi()
@injectable
abstract class ApiService {
  @factoryMethod
  factory ApiService(Dio dio) = _ApiService;

  @GET('/users/{id}')
  Future<User> getUser(@Path('id') int id);
}
```

### Implement Repository
```dart
@Injectable(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  final ApiService _api;
  
  @override
  Future<ApiResult<User>> getUser(int id) async {
    try {
      final user = await _api.getUser(id);
      return Success(user);
    } catch (e) {
      return NetworkExceptionHandler.handleException(e);
    }
  }
}
```

### Use in BLoC
```dart
@injectable
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUserUseCase _getUserUseCase;

  UserBloc(this._getUserUseCase) : super(UserInitial()) {
    on<LoadUser>(_onLoadUser);
  }
}
```

## Error Handling

The template includes a robust error handling system using `ApiResult`:

```dart
final result = await repository.getUser(1);

result.when(
  success: (user) => print('Success: ${user.name}'),
  failure: (message, statusCode) => print('Error: $message'),
);
```

## Database

Drift provides type-safe database operations:

```dart
// Define table
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
}

// Query
final users = await db.select(db.users).get();

// Insert
await db.into(db.users).insert(user);
```

## Contributing

1. Follow the existing architecture and patterns
2. Run code generation after changes
3. Write tests for new features
4. Keep layers separated

## License

This project is licensed under the MIT License.

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [BLoC Library](https://bloclibrary.dev/)
- [GetIt Documentation](https://pub.dev/packages/get_it)
- [Retrofit Documentation](https://pub.dev/packages/retrofit)
- [Drift Documentation](https://drift.simonbinder.eu/)

## Getting Started with Flutter

A few resources if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
