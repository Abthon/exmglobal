# Cookie Sharing Issue Between Better Auth SDK and Dio

## The Problem

Your organization API requests aren't working because **flutter_better_auth SDK** and **Dio** are using **separate HTTP clients with separate cookie jars**. When you log in with Better Auth, the session cookie is stored in Better Auth's HTTP client, but Dio doesn't have access to it.

## Why This Happens

1. **Better Auth SDK** uses its own HTTP client internally
2. **Dio** (for organization APIs) uses a separate HTTP client
3. Cookies are stored per HTTP client instance
4. They don't automatically share cookies

## Solutions

### Solution 1: Use Better Auth's HTTP Client for All API Calls (Recommended)

Instead of using Dio for organization APIs, make all your API calls through Better Auth's base URL. This way, all requests use the same HTTP client and share cookies automatically.

**However**, the flutter_better_auth SDK doesn't expose its HTTP client directly, so this isn't possible.

### Solution 2: Configure Your Backend Properly (Best Long-term Solution)

Make sure your Better Auth backend is configured to:

1. **Use HTTP-only cookies** (already doing this)
2. **Set correct SameSite policy**: Should be `lax` or `none` (with secure flag)
3. **Set correct Domain**: Should match your IP (`192.168.1.6`) or be empty for same-origin

In your Better Auth config:

```typescript
export const auth = betterAuth({
  // ... other config
  session: {
    cookieCache: {
      enabled: true,
      maxAge: 5 * 60, // 5 minutes
    },
  },
  // Make sure cookies are configured properly
  trustedOrigins: ["http://192.168.1.6:3000"],
});
```

### Solution 3: Manual Cookie Extraction (Current Workaround)

Since both HTTP clients can't share cookies automatically, you need to:

1. After login, extract the session cookie from the response
2. Manually add it to Dio's cookie jar

But this is complex because flutter_better_auth doesn't expose the cookies easily.

### Solution 4: Use a Shared Cookie Storage (What We Implemented)

We added `CookieManager` to Dio, but this only works if:
- Both clients are making requests to the SAME domain/IP
- The server is setting cookies with the correct domain
- The cookies aren't HttpOnly (or if they are, the platform handles them correctly)

## Current Status

✅ Both Better Auth SDK and Dio are using the same base URL: `http://192.168.1.6:3000`  
✅ Dio has CookieManager enabled  
❌ Cookies still not shared because they're separate HTTP client instances  

## Recommended Next Steps

### Option A: Check Your Better Auth Backend Cookies

1. Open your browser dev tools
2. Log in through your Flutter app
3. Check what cookies are being set
4. Verify:
   - Cookie domain (should be `192.168.1.6` or empty)
   - Cookie path (should be `/`)
   - SameSite setting (should be `Lax` or `None`)
   - Secure flag (should be `false` for HTTP)

### Option B: Test with Postman/Thunder Client

1. Make a login request to `http://192.168.1.6:3000/api/auth/sign-in`
2. Check if you get a `Set-Cookie` header in the response
3. Try making an organization API request with that cookie
4. If it works in Postman but not in Flutter, it's a cookie sharing issue

### Option C: Use Authorization Header Instead (Alternative Approach)

Instead of relying on cookies, you could:

1. After login, get the session token from Better Auth
2. Store it in secure storage
3. Add it as an Authorization header to all Dio requests

This requires modifying your Better Auth backend to support token-based auth OR extracting the session ID from the cookie and sending it as a header.

## Quick Test

Add this to your organization API call to see if cookies are being sent:

```dart
print('Cookies being sent: ${dio.options.headers}');
```

Check the Dio logs to see if the Cookie header is present in requests.

## The Real Issue

The fundamental problem is that **flutter_better_auth SDK doesn't provide a way to access its HTTP client or cookies**. This is a limitation of the SDK itself.

The best solution would be to either:
1. Use a different auth approach that gives you more control
2. Make all API calls through Better Auth's endpoints
3. Implement a custom auth solution that shares cookies properly

For now, try checking your backend cookie configuration and see if that helps!
