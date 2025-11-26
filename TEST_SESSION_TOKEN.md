# Testing Session Token Implementation

## Quick Test Checklist

### 1. Test Login Flow

**Steps:**
1. Run the app
2. Navigate to login screen
3. Enter valid credentials
4. Submit login

**Expected Results:**
- ✅ Login succeeds
- ✅ Console shows: `Session token stored: <token_value>`
- ✅ User is redirected to home screen

**Console Output to Look For:**
```
SignIn: Success - User: user@example.com
Session token stored: TNoIkZdfYHvNiRidq7B6k1H6506pfGKC
```

### 2. Test Subsequent API Request

**Steps:**
1. After successful login, navigate to a page that makes an API call
2. For example, the organization list page that calls `/api/mobile/organization`

**Expected Results:**
- ✅ Request includes `Cookie` header with session token
- ✅ API returns 200 status
- ✅ Data is loaded successfully

**Console Output to Look For:**
```
The printeddddd *** request ***
uri: http://192.168.1.6:3000/api/mobile/organization
method: GET
headers:
  Cookie: better-auth.session_token=TNoIkZdfYHvNiRidq7B6k1H6506pfGKC
  Content-Type: application/json
  Accept: application/json
```

### 3. Test Logout Flow

**Steps:**
1. Click logout button
2. Try to access a protected page

**Expected Results:**
- ✅ Session token is cleared from storage
- ✅ Subsequent requests fail with 401
- ✅ User is redirected to login

### 4. Manual cURL Test

You can also test the session token manually using cURL:

```bash
# Replace with your actual session token from the login response
curl -X GET http://192.168.1.6:3000/api/mobile/organization \
  -H "Cookie: better-auth.session_token=TNoIkZdfYHvNiRidq7B6k1H6506pfGKC" \
  -H "Content-Type: application/json"
```

**Expected Result:**
- Should return 200 with organization data

## Debugging Tips

### If Login Works But Subsequent Requests Fail:

1. **Check if token is being stored:**
   - Look for console log: `Session token stored: <token>`
   - If not present, check that the backend is returning the `token` field

2. **Check if token is being sent:**
   - Look for `Cookie` header in Dio logs
   - Should show: `Cookie: better-auth.session_token=<token>`

3. **Check token format:**
   - Token should be a string, not an object
   - Should match the format from backend (e.g., alphanumeric string)

### If Token is Not Being Stored:

1. Check the login response structure:
   ```dart
   // Add this to auth_repository_impl.dart temporarily
   print('Login response: ${authResponse.toJson()}');
   ```

2. Verify the response includes a `token` field:
   ```json
   {
     "user": {...},
     "token": "TNoIkZdfYHvNiRidq7B6k1H6506pfGKC",
     "session": {...}
   }
   ```

### If Token is Stored But Not Sent:

1. Check that `AuthInterceptor` is added to Dio:
   - Verify in `dio_provider.dart`
   - Should be before `CookieManager`

2. Check secure storage permissions:
   - iOS: Keychain access should be enabled
   - Android: No special permissions needed

## Common Issues

### Issue: "No session token in login response"
**Solution:** Backend is not returning the `token` field. Check your backend login endpoint.

### Issue: 401 errors on all requests
**Solution:** 
- Token might be expired
- Token format might be incorrect
- Backend might not be validating the cookie correctly

### Issue: Token not persisting after app restart
**Solution:** This is expected behavior with the current implementation. You may need to add session persistence logic.

## Production Checklist

Before deploying to production:

- [ ] Remove all `print()` statements that log tokens
- [ ] Add proper error handling for token storage failures
- [ ] Implement token refresh logic if needed
- [ ] Test on both iOS and Android devices
- [ ] Verify secure storage works on all platforms
- [ ] Add analytics for authentication failures
