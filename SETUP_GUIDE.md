# EXM Global - Better Auth Setup Guide

## ✅ What's Been Implemented

### 1. **Authentication System**
- ✅ Better Auth integration with freezed models
- ✅ Either-based error handling with dartz
- ✅ Custom Failure types for different error scenarios
- ✅ Clean login and signup screens
- ✅ Home screen with user profile sidebar

### 2. **Screens Created**

#### Login Screen (`/login`)
- Email and password authentication
- Password visibility toggle
- Error message display
- Loading states
- Navigation to signup

#### Signup Screen (`/signup`)
- Fields based on your backend schema:
  - Name (required)
  - Username (required, min 3 chars)
  - Email (required)
  - Phone (required)
  - Password (required, min 8 chars)
- Form validation
- Error handling
- Navigation to login after success

#### Home Screen (`/home`)
- Welcome message with user info
- Sidebar drawer with:
  - User profile (name, email, role)
  - Profile menu item
  - Settings menu item
  - About dialog
  - Logout button

### 3. **File Structure**

```
lib/
├── core/
│   ├── error/
│   │   └── failures.dart                    # Custom error types
│   ├── network/
│   │   ├── auth_interceptor.dart           # Token injection
│   │   └── dio_provider.dart               # Dio setup
│   └── routes/
│       └── app_router.dart                  # Navigation routes
├── feature/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── better_auth_data_source.dart
│   │   │   ├── models/
│   │   │   │   ├── user_model.dart
│   │   │   │   ├── session_model.dart
│   │   │   │   └── auth_response_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── login_screen.dart        # ✅ NEW
│   │       │   └── signup_screen.dart       # ✅ NEW
│   │       └── providers/
│   │           └── auth_providers.dart
│   └── home/
│       └── presentation/
│           └── pages/
│               └── home_screen.dart         # ✅ NEW
└── main.dart
```

## 🚀 How to Use

### 1. **Backend Configuration**

Make sure your Better Auth backend is running at `https://eem.et/api/auth` (as configured in `main.dart`).

Your backend should support these endpoints:
- `POST /signup` - Create new user
- `POST /signin/email` - Login with email/password
- `GET /session` - Get current session
- `POST /signout` - Logout

### 2. **Signup Flow**

```dart
// User fills form with:
- Name: "John Doe"
- Username: "johndoe" (min 3 chars)
- Email: "john@example.com"
- Phone: "+251912345678"
- Password: "SecurePass123" (min 8 chars)

// On submit:
1. Validates all fields
2. Calls Better Auth signup endpoint
3. On success: navigates to login
4. On error: shows error message
```

### 3. **Login Flow**

```dart
// User enters:
- Email: "john@example.com"
- Password: "SecurePass123"

// On submit:
1. Validates fields
2. Calls Better Auth signin endpoint
3. On success: stores session, shows welcome
4. On error: shows error message
```

### 4. **Navigation Routes**

```dart
'/'         → Onboarding Screen
'/login'    → Login Screen
'/signup'   → Signup Screen
'/home'     → Home Screen (with sidebar)
```

## 📝 Backend Schema Mapping

Your Next.js backend expects:

```typescript
{
  name: string,        // Full name
  username: string,    // Unique username (min 3 chars)
  email: string,       // Valid email
  phone: string,       // Phone number
  password: string,    // Min 8 characters
}
```

The Flutter app sends exactly this format to Better Auth, which then forwards to your backend.

## 🎨 Assets Setup

### Adding Your Logo

1. Place your logo in `assets/images/logo.png`
2. The pubspec.yaml is already configured to load assets from:
   - `assets/`
   - `assets/images/`

### Using the Logo

```dart
Image.asset(
  'assets/images/logo.png',
  width: 200,
  height: 200,
);
```

## 🔧 Customization

### Change Colors

Update the primary color in the screens:
```dart
// Current: Color(0xFF2263F6) - Blue
// Change to your brand color
backgroundColor: const Color(0xFFYOURCOLOR),
```

### Add More Fields to Signup

Edit `signup_screen.dart`:

```dart
// Add new field
final _countryController = TextEditingController();

// Add TextField
TextField(
  controller: _countryController,
  decoration: InputDecoration(
    labelText: 'Country',
    // ...
  ),
),

// Update signup call
await ref.read(currentUserProvider.notifier).signUp(
  name,
  email,
  password,
  // Add extra fields here
);
```

### Modify User Profile Display

Edit `home_screen.dart` to show more user information in the sidebar or main content.

## 🐛 Troubleshooting

### "No active session found" on app start
**This is normal!** The app checks for an existing session on startup. If there's none, it just means the user isn't logged in yet.

### "Authentication failed" on login
- Check that your Better Auth backend is running
- Verify the URL in `main.dart` is correct
- Check backend logs for errors
- Ensure the user exists in the database

### "Email already exists" on signup
The user already has an account. Direct them to login instead.

### Assets not loading
Run `flutter pub get` after adding assets to pubspec.yaml.

## 📱 Testing

### Test Signup
1. Run the app
2. Navigate to signup (`/signup`)
3. Fill in all required fields
4. Submit
5. Should navigate to login on success

### Test Login
1. Go to login (`/login`)
2. Enter credentials
3. Submit
4. Should show welcome message on success

### Test Logout
1. After logging in, open sidebar
2. Click "Logout"
3. Should return to login screen

## 🔐 Security Notes

- ✅ Passwords are never stored in the app
- ✅ Better Auth uses HTTP-only cookies for sessions
- ✅ Tokens are managed securely by Better Auth
- ✅ All API calls automatically include authentication
- ✅ Error messages don't expose sensitive information

## 📚 Next Steps

1. **Add your logo** to `assets/images/logo.png`
2. **Test the auth flow** with your backend
3. **Customize colors** to match your brand
4. **Add more screens** (profile edit, settings, etc.)
5. **Implement Retrofit API calls** for your business logic
6. **Add form validation** improvements if needed
7. **Implement "Forgot Password"** flow

## 🎯 Key Features

- ✅ Clean, modern UI
- ✅ Proper error handling
- ✅ Loading states
- ✅ Form validation
- ✅ Responsive design
- ✅ Type-safe with freezed
- ✅ Functional error handling with Either
- ✅ Clean architecture
- ✅ Easy to extend

## 💡 Tips

1. **Always check authState** before accessing user data
2. **Use ref.watch** for reactive updates
3. **Use ref.read** for one-time actions
4. **Handle all error cases** in your UI
5. **Test on real devices** for best results

---

**Your auth system is ready to use!** 🎉

Just add your logo, test with your backend, and start building your app features!
