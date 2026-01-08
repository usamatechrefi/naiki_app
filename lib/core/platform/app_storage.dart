import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// Centralized storage service for authentication and app state
class AppStorage {
  static const _storage = FlutterSecureStorage();
  
  // Secure Storage Keys (for sensitive data)
  static const _keyToken = 'auth_token';
  static const _keyUserRole = 'user_role';
  static const _keyUserId = 'user_id';
  
  // SharedPreferences Keys (for non-sensitive data)
  static const _keyFirstLaunch = 'is_first_launch';
  static const _keyOnboardingCompleted = 'onboarding_completed';

  // ==================== TOKEN MANAGEMENT ====================
  
  /// Save authentication token securely
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  /// Get authentication token
  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  /// Delete authentication token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _keyToken);
  }

  /// Check if a token is valid (exists and not expired)
  static bool isTokenValid(String? token) {
    if (token == null || token.isEmpty) return false;
    try {
      return !JwtDecoder.isExpired(token);
    } catch (_) {
      return false;
    }
  }

  // ==================== USER ROLE MANAGEMENT ====================
  
  /// Save user role (Donor or Recipient)
  static Future<void> saveUserRole(String role) async {
    await _storage.write(key: _keyUserRole, value: role);
  }

  /// Get user role
  static Future<String?> getUserRole() async {
    return await _storage.read(key: _keyUserRole);
  }

  /// Delete user role
  static Future<void> deleteUserRole() async {
    await _storage.delete(key: _keyUserRole);
  }

  // ==================== USER ID MANAGEMENT ====================
  
  /// Save user ID
  static Future<void> saveUserId(String userId) async {
    await _storage.write(key: _keyUserId, value: userId);
  }

  /// Get user ID
  static Future<String?> getUserId() async {
    return await _storage.read(key: _keyUserId);
  }

  /// Delete user ID
  static Future<void> deleteUserId() async {
    await _storage.delete(key: _keyUserId);
  }

  // ==================== APP STATE MANAGEMENT ====================
  
  /// Check if this is the first app launch
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFirstLaunch) ?? true;
  }

  /// Mark first launch as completed
  static Future<void> setFirstLaunchCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstLaunch, false);
  }

  /// Check if onboarding is completed
  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  /// Mark onboarding as completed
  static Future<void> setOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, true);
  }

  // ==================== AUTHENTICATION STATE ====================
  
  /// Check if user is logged in (has valid token)
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return isTokenValid(token);
  }

  /// Get complete user session data
  /// Returns empty map if token is invalid or expired
  static Future<Map<String, String?>> getUserSession() async {
    final token = await getToken();
    
    // Auto-clear session if token is expired
    if (token != null && !isTokenValid(token)) {
      await clearUserSession();
      return {
        'token': null,
        'role': null,
        'userId': null,
      };
    }

    return {
      'token': token,
      'role': await getUserRole(),
      'userId': await getUserId(),
    };
  }

  // ==================== LOGOUT ====================
  
  /// Clear all user session data (logout)
  static Future<void> clearUserSession() async {
    await deleteToken();
    await deleteUserRole();
    await deleteUserId();
  }

  /// Complete app reset (for testing or complete logout)
  static Future<void> clearAllData() async {
    await clearUserSession();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _storage.deleteAll();
  }
}
