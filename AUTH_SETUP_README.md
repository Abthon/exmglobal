# Better Auth Integration with Retrofit

This project uses Better Auth for authentication with proper error handling using `dartz` Either types and freezed models. The auth tokens are automatically injected into Retrofit API calls via Dio interceptors.

## Architecture Overview

### 1. **Error Handling with Freezed**
Custom error types are defined in `lib/core/error/failures.dart`:
- `ServerFailure` - Server-side errors
- `NetworkFailure` - Network connectivity issues
- `AuthenticationFailure` - Auth-related errors
- `ValidationFailure` - Input validation errors
- `UnknownFailure` - Unexpected errors

### 2. **Freezed Models**
Auth models are defined with freezed for immutability:
- `UserModel` - User data from Better Auth
- `SessionModel` - Session/token information
- `AuthResponseModel` - Combined auth response

### 3. **Data Flow**

```
Better Auth SDK → BetterAuthDataSource → AuthRepository → AuthController → UI
                     ↓ (Either<Failure, T>)
```

All data operations return `Either<Failure, T>` for explicit error handling.

## Usage

### Authentication

#### Sign In
```dart
final authController = ref.read(currentUserProvider.notifier);
await authController.signIn(email, password);

// Handle state in UI
ref.watch(currentUserProvider).when(
  data: (user) => Text('Welcome ${user?.name}'),
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => Text('Error: ${error.toString()}'),
);
```

#### Sign Up
```dart
await authController.signUp(name, email, password);
```

#### Sign Out
```dart
await authController.signOut();
```

#### Get Current User
```dart
final userState = ref.watch(currentUserProvider);
```

### API Calls with Retrofit

#### 1. Create your Retrofit API interface
```dart
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'api_service.g.dart';

@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio) = _ApiService;

  @GET('/users/profile')
  Future<UserProfile> getProfile();

  @POST('/posts')
  Future<Post> createPost(@Body() PostRequest request);
}
```

#### 2. Use the Dio provider with auth interceptor
```dart
final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider); // This includes auth interceptor
  return ApiService(dio);
});
```

#### 3. Make authenticated API calls
```dart
final apiService = ref.read(apiServiceProvider);

try {
  final profile = await apiService.getProfile();
  // The Bearer token is automatically added to the request
} catch (e) {
  // Handle errors
}
```

### Configuration

#### Update API Base URL
Edit `lib/core/network/dio_provider.dart`:
```dart
final dio = Dio(BaseOptions(
  baseUrl: 'https://your-api-base-url.com', // Change this
  connectTimeout: const Duration(seconds: 30),
  receiveTimeout: const Duration(seconds: 30),
));
```

#### Better Auth Client Configuration
The Better Auth client is configured in `BetterAuthDataSource`. Make sure your Better Auth backend URL is set in your app initialization:

```dart
void main() {
  FlutterBetterAuth.configure(
    baseUrl: 'https://your-better-auth-backend.com',
  );
  runApp(ProviderScope(child: MyApp()));
}
```

## Error Handling Patterns

### In Repositories
```dart
Future<Either<Failure, User>> getUser() async {
  try {
    final result = await dataSource.fetchUser();
    return result.fold(
      (failure) => Left(failure),
      (user) => Right(user),
    );
  } catch (e) {
    return Left(Failure.unknown(message: e.toString()));
  }
}
```

### In UI with Riverpod
```dart
ref.watch(currentUserProvider).when(
  data: (user) {
    // Success state
    return UserProfile(user: user);
  },
  loading: () {
    // Loading state
    return LoadingIndicator();
  },
  error: (error, stack) {
    // Error state - error is a Failure object
    if (error is AuthenticationFailure) {
      return LoginPrompt();
    }
    return ErrorWidget(message: error.toString());
  },
);
```

## Token Management

The `AuthInterceptor` automatically:
1. Retrieves the access token from Better Auth before each request
2. Adds it as a Bearer token to the Authorization header
3. Handles 401 Unauthorized responses (token expiration)

## File Structure

```
lib/
├── core/
│   ├── error/
│   │   └── failures.dart              # Custom error types
│   └── network/
│       ├── auth_interceptor.dart      # Dio interceptor for auth
│       └── dio_provider.dart          # Dio instance with interceptor
└── feature/
    └── auth/
        ├── data/
        │   ├── datasources/
        │   │   └── better_auth_data_source.dart  # Better Auth SDK wrapper
        │   ├── models/
        │   │   ├── user_model.dart               # Freezed user model
        │   │   ├── session_model.dart            # Freezed session model
        │   │   └── auth_response_model.dart      # Freezed response model
        │   └── repositories/
        │       └── auth_repository_impl.dart     # Repository implementation
        ├── domain/
        │   ├── entities/
        │   │   └── user_entity.dart              # Domain user entity
        │   └── repositories/
        │       └── auth_repository.dart          # Repository interface
        └── presentation/
            └── providers/
                └── auth_providers.dart           # Riverpod providers
```

## Regenerating Code

When you modify freezed models, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

## Benefits of This Setup

1. **Type Safety**: Either types make error handling explicit
2. **Immutability**: Freezed models prevent accidental mutations
3. **Automatic Token Injection**: No need to manually add tokens to each request
4. **Clean Architecture**: Separation of concerns with clear layers
5. **Testability**: Easy to mock repositories and data sources
6. **Error Traceability**: Custom failure types for better debugging

## Next Steps

1. Configure your Better Auth backend URL
2. Update the API base URL in `dio_provider.dart`
3. Create your Retrofit API interfaces
4. Use the `dioProvider` for all authenticated API calls
5. Handle errors appropriately in your UI using the Failure types
