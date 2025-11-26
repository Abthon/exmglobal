# 404 Endpoint Fix

## Problem Fixed
The login endpoint was returning a 404 error because of a double `/api` in the URL path.

### Before (Incorrect)
- Base URL: `http://192.168.1.6:3000/api`
- Endpoint: `/api/mobile/user/login`
- **Final URL**: `http://192.168.1.6:3000/api/api/mobile/user/login` ❌ (double /api)

### After (Fixed)
- Base URL: `http://192.168.1.6:3000`
- Endpoint: `/api/mobile/user/login`
- **Final URL**: `http://192.168.1.6:3000/api/mobile/user/login` ✅

## File Changed
- `lib/core/network/dio_provider.dart` - Removed `/api` from base URL

## Next Steps

### 1. Verify Server URL
Make sure your server is actually running on `192.168.1.6:3000`. You can test this by:

```bash
# Test if server is reachable
curl http://192.168.1.6:3000/api/mobile/user/login -X POST \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test"}'
```

### 2. Update IP Address if Needed
If your server is running on a different IP, update the base URL in `dio_provider.dart`:

```dart
// Common alternatives:
baseUrl: 'http://localhost:3000',        // Local development
baseUrl: 'http://127.0.0.1:3000',       // Local loopback
baseUrl: 'http://10.0.2.2:3000',        // Android emulator
baseUrl: 'http://192.168.1.6:3000',     // Local network IP
```

### 3. Check Server Logs
When you try to login, check your server logs to see if the request is reaching the correct endpoint.

### 4. Test the Fix
1. Run the app
2. Try to login
3. Check console logs - you should no longer see the 404 error
4. If you still get 404, verify the server URL and endpoint path

## Troubleshooting

### Still Getting 404?
1. **Check server is running**: Make sure your backend server is actually running
2. **Verify IP address**: Use `ipconfig` (Windows) or `ifconfig` (Mac/Linux) to find your actual IP
3. **Check firewall**: Ensure port 3000 is not blocked
4. **Test with browser**: Try accessing `http://192.168.1.6:3000` in your browser

### Getting Connection Refused?
- Server is not running
- Wrong IP address
- Wrong port number
- Firewall blocking the connection

### Getting Different Error?
- Check server logs for the actual error
- Verify the endpoint exists on your backend
- Check request body format matches what server expects
