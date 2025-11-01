# Quick Reference Guide

## Architecture Overview

This template follows **Clean Architecture** principles with three main layers:

### 1. Presentation Layer (`presentation/`)
- **UI Components**: Screens, Widgets
- **State Management**: BLoC/Cubit (flutter_bloc)
- **Dependency**: Domain layer only

### 2. Domain Layer (`domain/`)
- **Use Cases**: Business logic
- **Repository Interfaces**: Abstract contracts
- **Entities**: Business models
- **Dependency**: None (pure Dart)

### 3. Data Layer (`data/`)
- **Repository Implementations**: Concrete implementations
- **Data Sources**: Remote (API) and Local (Database)
- **Models**: Data transfer objects with JSON serialization
- **Dependency**: Domain layer

## Key Technologies

### 1. Dependency Injection (Injectable + GetIt)

**Annotations:**
```dart
@injectable          // Standard registration
@lazySingleton      // Singleton instance
@singleton          // Eager singleton
@module             // For external dependencies
@Injectable(as: InterfaceType)  // Register as interface
```

**Usage:**
```dart
// Get instance
final bloc = getIt<ProductsBloc>();

// In widget
BlocProvider(
  create: (_) => getIt<ProductsBloc>(),
  child: MyWidget(),
)
```

### 2. Retrofit (API Calls)

**Annotations:**
```dart
@GET('/path')           // GET request
@POST('/path')          // POST request
@PUT('/path')           // PUT request
@DELETE('/path')        // DELETE request
@PATCH('/path')         // PATCH request

@Path('id')             // Path parameter
@Query('name')          // Query parameter
@Body()                 // Request body
@Header('name')         // Header
@Headers({'key': 'value'})  // Multiple headers
```

**Example:**
```dart
@GET('/users/{id}')
Future<UserModel> getUser(
  @Path('id') int id,
  @Query('include') String? include,
);

@POST('/users')
Future<UserModel> createUser(@Body() UserModel user);
```

### 3. Drift (Local Database)

**Column Types:**
```dart
IntColumn get id => integer()();
TextColumn get name => text()();
RealColumn get price => real()();
BoolColumn get isActive => boolean()();
DateTimeColumn get createdAt => dateTime()();
BlobColumn get data => blob()();
```

**Modifiers:**
```dart
.autoIncrement()                        // Auto increment
.nullable()                             // Allow null
.withLength(min: 1, max: 100)          // Text length
.withDefault(Constant(value))          // Default value
.references(TableName, #columnName)    // Foreign key
```

**Queries:**
```dart
// Select all
await db.select(db.users).get();

// Select with where
await (db.select(db.users)
  ..where((tbl) => tbl.age.isBiggerThanValue(18))
).get();

// Insert
await db.into(db.users).insert(user);

// Update
await db.update(db.users).replace(user);

// Delete
await (db.delete(db.users)
  ..where((tbl) => tbl.id.equals(1))
).go();

// Watch (stream)
db.select(db.users).watch();
```

### 4. JSON Serialization

**Annotations:**
```dart
@JsonSerializable()                     // Enable serialization
@JsonKey(name: 'api_name')             // Custom JSON key
@JsonKey(includeFromJson: false)       // Skip from JSON
@JsonKey(includeToJson: false)         // Skip to JSON
@JsonKey(ignore: true)                 // Ignore completely
@JsonKey(defaultValue: value)          // Default value
```

**Example:**
```dart
@JsonSerializable()
class User {
  final int id;
  @JsonKey(name: 'user_name')
  final String username;
  @JsonKey(ignore: true)
  final String? password;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
```

### 5. ApiResult (Result Pattern)

**Usage:**
```dart
// Return from repository
Future<ApiResult<User>> getUser(int id) async {
  try {
    final user = await _api.getUser(id);
    return Success(user);
  } catch (e) {
    return NetworkExceptionHandler.handleException(e);
  }
}

// Handle in use case/bloc
final result = await getUser(1);

result.when(
  success: (user) => print('Got user: ${user.name}'),
  failure: (message, code) => print('Error: $message'),
);

// Or use pattern matching
switch (result) {
  case Success(data: final user):
    print('User: ${user.name}');
  case Failure(message: final msg):
    print('Error: $msg');
  case Loading():
    print('Loading...');
}

// Or get data directly
final user = result.dataOrNull;  // Returns null if not success
final error = result.errorOrNull;  // Returns null if not failure
```

## Common Patterns

### Repository Pattern
```dart
// 1. Define interface (domain layer)
abstract class UserRepository {
  Future<ApiResult<User>> getUser(int id);
}

// 2. Implement (data layer)
@Injectable(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  final ApiService _api;
  final LocalDataSource _local;

  UserRepositoryImpl(this._api, this._local);

  @override
  Future<ApiResult<User>> getUser(int id) async {
    try {
      // Try cache first
      final cached = await _local.getUser(id);
      if (cached != null) return Success(cached);

      // Fetch from API
      final user = await _api.getUser(id);
      
      // Cache it
      await _local.saveUser(user);
      
      return Success(user);
    } catch (e) {
      return NetworkExceptionHandler.handleException(e);
    }
  }
}
```

### Use Case Pattern
```dart
@injectable
class GetUserUseCase {
  final UserRepository _repository;

  GetUserUseCase(this._repository);

  Future<ApiResult<User>> call(int id) async {
    // Add business logic here
    return await _repository.getUser(id);
  }
}
```

### BLoC Pattern
```dart
@injectable
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUserUseCase _getUserUseCase;

  UserBloc(this._getUserUseCase) : super(UserInitial()) {
    on<LoadUser>(_onLoadUser);
  }

  Future<void> _onLoadUser(
    LoadUser event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    
    final result = await _getUserUseCase(event.userId);
    
    result.when(
      success: (user) => emit(UserLoaded(user)),
      failure: (message, _) => emit(UserError(message)),
    );
  }
}
```

## File Generation Commands

```bash
# Generate all files
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for changes (recommended during development)
flutter pub run build_runner watch --delete-conflicting-outputs

# Clean generated files
flutter pub run build_runner clean
```

## Common Errors and Solutions

### "Target of URI hasn't been generated"
**Solution:** Run build_runner to generate files

### "The method 'init' isn't defined"
**Solution:** Generate injection.config.dart with build_runner

### Dependency injection not working
**Solution:** 
1. Check class has `@injectable` annotation
2. Run build_runner
3. Ensure `configureDependencies()` is called in main()

### Database changes not reflecting
**Solution:**
1. Increment `schemaVersion` in app_database.dart
2. Add migration logic
3. Run build_runner
4. Uninstall and reinstall app (or clear app data)

## Project Checklist

- [ ] Run `flutter pub get`
- [ ] Run `flutter pub run build_runner build --delete-conflicting-outputs`
- [ ] Update `ApiConstants.baseUrl` with your API URL
- [ ] Create your models in `common/data/models/`
- [ ] Define API endpoints in `api_service.dart`
- [ ] Create database tables in `core/database/tables/`
- [ ] Update `app_database.dart` with your tables
- [ ] Implement repositories
- [ ] Create use cases
- [ ] Build UI with BLoC
- [ ] Test everything!
