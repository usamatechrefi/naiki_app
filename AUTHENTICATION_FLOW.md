# Authentication & Navigation Flow - Implementation Guide

## Overview
This document describes the complete authentication and navigation flow implemented in the Naiki App for both Donor and Recipient roles.

## Architecture Components

### 1. Storage Services

#### **AppStorage** (`core/platform/app_storage.dart`)
Centralized storage service managing:
- **Secure Storage** (FlutterSecureStorage): Sensitive data (tokens, user roles, user IDs)
- **SharedPreferences**: Non-sensitive app state (first launch, onboarding completion)

**Key Methods:**
```dart
// Token Management
AppStorage.saveToken(String token)
AppStorage.getToken() → String?
AppStorage.deleteToken()

// User Role Management
AppStorage.saveUserRole(String role)  // 'Donor' or 'Recipient'
AppStorage.getUserRole() → String?

// App State
AppStorage.isFirstLaunch() → bool
AppStorage.setFirstLaunchCompleted()
AppStorage.isOnboardingCompleted() → bool
AppStorage.setOnboardingCompleted()

// Session Management
AppStorage.isLoggedIn() → bool
AppStorage.getUserSession() → Map<String, String?>
AppStorage.clearUserSession()  // Logout
```

### 2. State Management

#### **AuthSessionProvider** (`features/auth/state/auth_session_provider.dart`)
Manages real-time authentication session state using Riverpod.

**State Model:**
```dart
class AuthSessionState {
  final bool isLoggedIn;
  final String? userRole;  // 'Donor' or 'Recipient'
  final String? userId;
  final String? token;
  final bool isLoading;
}
```

**Key Methods:**
```dart
// Save session after login/signup
authSession.saveSession(
  token: token,
  userRole: userRole,
  userId: userId,
)

// Logout
authSession.logout()

// Refresh session
authSession.refreshSession()
```

### 3. Navigation Flow

## Flow Diagrams

### First Launch Flow
```
App Launch
    ↓
Splash Screen (3s animation)
    ↓
Check: isFirstLaunch()
    ↓
[TRUE] → Onboarding Screens (3 pages)
    ↓
User completes onboarding
    ↓
Mark: setOnboardingCompleted()
    ↓
Welcome Screen
```

### Signup Flow
```
Welcome Screen
    ↓
User selects role (Donor/Recipient)
    ↓
Signup Form
    ↓
Submit signup
    ↓
OTP Verification
    ↓
verifyOtp() success
    ↓
Save session:
  - Token
  - User Role
  - User ID
    ↓
Navigate to Dashboard (role-based)
```

### Subsequent Launch Flow (Logged In)
```
App Launch
    ↓
Splash Screen (3s animation)
    ↓
Check: isLoggedIn()
    ↓
[TRUE] → Get userRole
    ↓
Navigate to Dashboard:
  - Donor → DonorDashboard
  - Recipient → RecipientDashboard
```

### Subsequent Launch Flow (Logged Out)
```
App Launch
    ↓
Splash Screen (3s animation)
    ↓
Check: isLoggedIn()
    ↓
[FALSE] → Check: isOnboardingCompleted()
    ↓
[TRUE] → Welcome Screen
```

### Logout Flow
```
User taps Logout
    ↓
Show confirmation dialog
    ↓
User confirms
    ↓
Clear session:
  - AppStorage.clearUserSession()
  - authSessionProvider.logout()
    ↓
Navigate to Welcome Screen
(clear navigation stack)
```

## Implementation Details

### Splash Screen Logic
**File:** `features/auth/ui/splash/splash_screen.dart`

```dart
Future<void> _handleNavigation() async {
  await Future.delayed(const Duration(milliseconds: 3000));

  final isLoggedIn = await AppStorage.isLoggedIn();
  final userRole = await AppStorage.getUserRole();

  if (isLoggedIn && userRole != null) {
    // Navigate to appropriate dashboard
    _navigateToDashboard(userRole);
  } else {
    final onboardingCompleted = await AppStorage.isOnboardingCompleted();
    
    if (onboardingCompleted) {
      _navigateToWelcome();
    } else {
      _navigateToOnboarding();
    }
  }
}
```

### Onboarding Completion
**File:** `features/auth/ui/onboarding/onboarding_screen.dart`

```dart
Future<void> _navigateToWelcome() async {
  // Mark onboarding as completed
  await AppStorage.setOnboardingCompleted();
  
  if (mounted) {
    Navigator.of(context).pushReplacementNamed('/welcome');
  }
}
```

### OTP Verification & Session Save
**File:** `features/auth/state/auth_notifier.dart`

```dart
Future<bool> verifyOtp({required String cnic, required String otp}) async {
  final response = await _otpService.verifyOtp(request);

  if (response.token.isNotEmpty) {
    // Save to secure storage
    await TokenStorage.saveToken(response.token);
    await AppStorage.saveUserRole(response.userTypeName);
    await AppStorage.saveUserId(response.userId);

    // Update auth session provider
    final authSession = _ref.read(authSessionProvider.notifier);
    await authSession.saveSession(
      token: response.token,
      userRole: response.userTypeName,
      userId: response.userId,
    );
  }
  
  return true;
}
```

### Logout Implementation
**Files:** 
- `features/recipient/ui/dashboard/dashboard_screen.dart`
- `features/donor/ui/widgets/custom_donor_bottom_nav_bar.dart`

```dart
Future<void> _handleLogout() async {
  final confirmed = await showConfirmationDialog(
    context,
    title: 'Logout',
    message: 'Are you sure you want to logout?',
    confirmText: 'Logout',
    isDestructive: true,
  );

  if (confirmed == true) {
    // Clear user session
    await AppStorage.clearUserSession();
    
    // Update auth session provider
    final authSession = ref.read(authSessionProvider.notifier);
    await authSession.logout();
    
    // Clear navigation stack and go to Welcome Screen
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.welcome,
        (route) => false,
      );
    }
  }
}
```

## User Experience

### First Time User
1. **Launch App** → Sees splash screen
2. **Onboarding** → Views 3 informative screens
3. **Welcome** → Chooses Donor or Recipient
4. **Signup** → Completes registration
5. **OTP** → Verifies phone number
6. **Dashboard** → Lands on role-specific dashboard

### Returning User (Logged In)
1. **Launch App** → Sees splash screen
2. **Auto-Navigate** → Directly to their dashboard (no login required)

### Returning User (Logged Out)
1. **Launch App** → Sees splash screen
2. **Welcome Screen** → Can login or signup
3. **No Onboarding** → Onboarding is skipped (already seen)

## Security Features

1. **Secure Token Storage**: Uses FlutterSecureStorage for authentication tokens
2. **Session Management**: Centralized session state with automatic cleanup
3. **Role-Based Access**: User role determines dashboard access
4. **Logout Confirmation**: Prevents accidental logouts
5. **Complete Session Clear**: All user data removed on logout

## Dependencies

```yaml
dependencies:
  flutter_secure_storage: ^latest
  shared_preferences: ^latest
  flutter_riverpod: ^latest
```

## Testing Scenarios

### Test Case 1: First Launch
- **Given**: Fresh app install
- **When**: User launches app
- **Then**: Shows Splash → Onboarding → Welcome

### Test Case 2: Signup & Login
- **Given**: User completes signup and OTP
- **When**: Session is saved
- **Then**: Navigates to correct dashboard based on role

### Test Case 3: App Restart (Logged In)
- **Given**: User is logged in
- **When**: User closes and reopens app
- **Then**: Shows Splash → Dashboard (no login required)

### Test Case 4: Logout
- **Given**: User is logged in
- **When**: User logs out
- **Then**: Session cleared, navigates to Welcome

### Test Case 5: App Restart (After Logout)
- **Given**: User logged out
- **When**: User closes and reopens app
- **Then**: Shows Splash → Welcome (no onboarding)

## Troubleshooting

### Issue: User stuck in login loop
**Solution**: Check if token is being saved correctly in `verifyOtp()`

### Issue: Onboarding shows every time
**Solution**: Verify `AppStorage.setOnboardingCompleted()` is called

### Issue: Wrong dashboard after login
**Solution**: Check `userRole` value matches 'Donor' or 'Recipient' exactly

### Issue: Session not persisting
**Solution**: Ensure `authSessionProvider.saveSession()` is called after OTP verification

## Future Enhancements

1. **Token Refresh**: Implement automatic token refresh before expiry
2. **Biometric Auth**: Add fingerprint/face ID for quick login
3. **Remember Me**: Optional persistent login
4. **Multi-Device**: Manage sessions across multiple devices
5. **Session Timeout**: Auto-logout after inactivity

## Maintenance Notes

- **Storage Keys**: Defined in `AppStorage` class constants
- **Routes**: Centralized in `AppRoutes` class
- **Session State**: Managed by `AuthSessionProvider`
- **UI Feedback**: Uses existing `ConfirmationDialog` component

---

**Last Updated**: 2025-12-19
**Version**: 1.0.0
**Author**: Development Team
