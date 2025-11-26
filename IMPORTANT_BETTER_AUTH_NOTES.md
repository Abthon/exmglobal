# Important Better Auth Implementation Notes

## ✅ Setup Complete

Your Better Auth integration is now fully functional with:
- ✅ Freezed models (abstract classes)
- ✅ Either error handling with dartz
- ✅ Custom Failure types
- ✅ Dio interceptor for API calls
- ✅ All code generated successfully

## 🔑 Key Implementation Details

### 1. Better Auth Token Management

**Important:** Better Auth manages authentication tokens **internally** via HTTP-only cookies and secure storage. You **cannot** directly access the JWT token from the client side for security reasons.

#### How Authentication Works:
```dart
// ✅ Sign in - Better Auth stores token automatically
await authController.signIn(email, password);

// ✅ Make API calls - Token is sent automatically via cookies
final response = await apiService.getData();

// ❌ Don't try to manually extract and add Bearer tokens
// Better Auth handles this automatically!
```

### 2. Session vs Token

- **Session**: Managed by Better Auth SDK, stored securely
- **Token**: HTTP-only cookie, automatically included in requests
- **Your API**: Should validate the Better Auth cookie, not expect Bearer tokens

### 3. API Integration Patterns

#### Option A: Same Domain (Recommended)
If your API is on the same domain as Better Auth:
```dart
// Tokens are automatically included via cookies
final dio = Dio(BaseOptions(
  baseUrl: 'https://your-api.com',
  // No need for auth interceptor!
));
```

#### Option B: Different Domain (CORS Required)
If your API is separate from Better Auth:
```dart
// Configure CORS on your backend to accept credentials
final dio = Dio(BaseOptions(
  baseUrl: 'https://your-api.com',
));

// Enable credentials
dio.options.extra['withCredentials'] = true;
```

#### Option C: Custom Bearer Token (Advanced)
If you MUST use Bearer tokens, configure Better Auth backend to expose tokens:
```typescript
// On your Better Auth backend
export const auth = betterAuth({
  session: {
    expiresIn: 60 * 60 * 24 * 7, // 7 days
    updateAge: 60 * 60 * 24, // 1 day
    cookieCache: {
      enabled: true,
      maxAge: 5 * 60, // 5 minutes
    },
  },
  // Expose token in response (less secure)
  advanced: {
    generateSession: async (data) => {
      return {
        session: data.session,
        token: data.session.token, // Expose token
        user: data.user,
      };
    },
  },
});
```

### 4. Current Implementation

The `AuthInterceptor` currently checks for an active session. Modify it based on your needs:

```dart
// lib/core/network/auth_interceptor.dart
@override
void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
  final tokenResult = await authRepository.getAccessToken();

  tokenResult.fold(
    (failure) {
      // No active session - continue without auth
      handler.next(options);
    },
    (token) {
      // Session exists - Better Auth handles cookies automatically
      // Only add Bearer if your backend specifically needs it
      // options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    },
  );
}
```

### 5. Error Handling

All auth operations return `Either<Failure, T>`:

```dart
final result = await authRepository.signIn(email, password);

result.fold(
  (failure) {
    // Handle different failure types
    if (failure is AuthenticationFailure) {
      print('Invalid credentials: ${failure.message}');
    } else if (failure is NetworkFailure) {
      print('Network error: ${failure.message}');
    }
  },
  (user) {
    print('Logged in: ${user.name}');
  },
);
```

### 6. Freezed Models

All models are **abstract classes** (required by freezed):

```dart
@freezed
abstract class UserModel with _$UserModel {
  const UserModel._();
  
  const factory UserModel({
    required String id,
    required String email,
    required String name,
    String? role,
  }) = _UserModel;
  
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
      
  // Convert to domain entity
  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    role: role,
  );
}
```

## 🚀 Quick Start

### 1. Configure Better Auth Backend URL
```dart
void main() {
  FlutterBetterAuth.configure(
    baseUrl: 'https://your-better-auth-backend.com',
  );
  runApp(ProviderScope(child: MyApp()));
}
```

### 2. Use Authentication
```dart
// Sign in
final authController = ref.read(currentUserProvider.notifier);
await authController.signIn(email, password);

// Watch auth state
ref.watch(currentUserProvider).when(
  data: (user) => Text('Hello ${user?.name}'),
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => Text('Error: $error'),
);
```

### 3. Make API Calls
```dart
// Create your Retrofit service
final apiService = ref.read(apiServiceProvider);

// Make authenticated calls
final data = await apiService.getUserProfile();
// Better Auth cookies are automatically included!
```

## 📝 Common Issues

### Issue: "No access token available"
**Solution:** This is normal! Better Auth uses HTTP-only cookies, not accessible tokens. Your API should validate the cookie, not expect a Bearer token.

### Issue: CORS errors on API calls
**Solution:** Configure your backend to accept credentials:
```dart
// Backend (Node.js/Express example)
app.use(cors({
  origin: 'https://your-app.com',
  credentials: true,
}));
```

### Issue: Session not persisting
**Solution:** Better Auth handles persistence automatically. Ensure your backend is configured correctly and cookies are enabled.

## 🔧 Regenerating Code

When you modify freezed models:
```bash
dart run build_runner build --delete-conflicting-outputs
```

## 📚 File Structure

```
lib/
├── core/
│   ├── error/
│   │   └── failures.dart              # Custom error types (abstract class)
│   └── network/
│       ├── auth_interceptor.dart      # Session checker
│       └── dio_provider.dart          # Dio with interceptor
└── feature/
    └── auth/
        ├── data/
        │   ├── datasources/
        │   │   └── better_auth_data_source.dart  # Better Auth wrapper
        │   ├── models/                           # Freezed models (abstract)
        │   │   ├── user_model.dart
        │   │   ├── session_model.dart
        │   │   └── auth_response_model.dart
        │   └── repositories/
        │       └── auth_repository_impl.dart     # Either-based repo
        ├── domain/
        │   ├── entities/
        │   │   └── user_entity.dart
        │   └── repositories/
        │       └── auth_repository.dart
        └── presentation/
            └── providers/
                └── auth_providers.dart           # Riverpod providers
```

## ✨ Benefits

1. **Type Safety**: Either types make errors explicit
2. **Security**: HTTP-only cookies prevent XSS attacks
3. **Simplicity**: No manual token management
4. **Immutability**: Freezed models prevent bugs
5. **Clean Architecture**: Clear separation of concerns

## 🎯 Next Steps

1. Configure your Better Auth backend URL
2. Test authentication flow
3. Create your Retrofit API interfaces
4. Make authenticated API calls (cookies handled automatically!)
5. Handle errors using the Failure types in your UI

---

**Remember:** Better Auth is designed to be secure by default. The tokens are intentionally hidden from client-side JavaScript to prevent theft. Trust the cookie-based authentication!
