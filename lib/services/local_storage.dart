import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/leaderboard.dart';
import '../config/app_config.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  SharedPreferences? _prefs;

  // Initialize the service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Check if service is initialized
  bool get isInitialized => _prefs != null;

  // User authentication
  Future<bool> saveUser(User user) async {
    if (!isInitialized) await init();
    try {
      final userJson = jsonEncode(user.toJson());
      return await _prefs!.setString(AppConfig.userDataKey, userJson);
    } catch (e) {
      print('Error saving user: $e');
      return false;
    }
  }

  User? getUser() {
    if (!isInitialized) return null;
    try {
      final userJson = _prefs!.getString(AppConfig.userDataKey);
      if (userJson != null) {
        final userMap = jsonDecode(userJson);
        return User.fromJson(userMap);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<bool> clearUser() async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.remove(AppConfig.userDataKey);
    } catch (e) {
      print('Error clearing user: $e');
      return false;
    }
  }

  // JWT Token
  Future<bool> saveToken(String token) async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.setString(AppConfig.jwtTokenKey, token);
    } catch (e) {
      print('Error saving token: $e');
      return false;
    }
  }

  String? getToken() {
    if (!isInitialized) return null;
    try {
      return _prefs!.getString(AppConfig.jwtTokenKey);
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  Future<bool> clearToken() async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.remove(AppConfig.jwtTokenKey);
    } catch (e) {
      print('Error clearing token: $e');
      return false;
    }
  }

  // App theme
  Future<bool> saveThemeMode(String themeMode) async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.setString(AppConfig.appThemeKey, themeMode);
    } catch (e) {
      print('Error saving theme mode: $e');
      return false;
    }
  }

  String? getThemeMode() {
    if (!isInitialized) return null;
    try {
      return _prefs!.getString(AppConfig.appThemeKey);
    } catch (e) {
      print('Error getting theme mode: $e');
      return null;
    }
  }

  // Onboarding status
  Future<bool> saveOnboardingCompleted(bool completed) async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.setBool(AppConfig.onboardingCompletedKey, completed);
    } catch (e) {
      print('Error saving onboarding status: $e');
      return false;
    }
  }

  bool? getOnboardingCompleted() {
    if (!isInitialized) return null;
    try {
      return _prefs!.getBool(AppConfig.onboardingCompletedKey);
    } catch (e) {
      print('Error getting onboarding status: $e');
      return null;
    }
  }

  // User preferences
  Future<bool> saveUserPreference(String key, dynamic value) async {
    if (!isInitialized) await init();
    try {
      if (value is String) {
        return await _prefs!.setString(key, value);
      } else if (value is int) {
        return await _prefs!.setInt(key, value);
      } else if (value is double) {
        return await _prefs!.setDouble(key, value);
      } else if (value is bool) {
        return await _prefs!.setBool(key, value);
      } else if (value is List<String>) {
        return await _prefs!.setStringList(key, value);
      } else {
        // For complex objects, convert to JSON string
        final jsonString = jsonEncode(value);
        return await _prefs!.setString(key, jsonString);
      }
    } catch (e) {
      print('Error saving preference $key: $e');
      return false;
    }
  }

  dynamic getUserPreference(String key) {
    if (!isInitialized) return null;
    try {
      // Try different data types
      if (_prefs!.containsKey(key)) {
        // Try string
        final stringValue = _prefs!.getString(key);
        if (stringValue != null) {
          // Check if it's a JSON string
          if (stringValue.startsWith('{') || stringValue.startsWith('[')) {
            try {
              return jsonDecode(stringValue);
            } catch (e) {
              return stringValue;
            }
          }
          return stringValue;
        }

        // Try int
        final intValue = _prefs!.getInt(key);
        if (intValue != null) return intValue;

        // Try double
        final doubleValue = _prefs!.getDouble(key);
        if (doubleValue != null) return doubleValue;

        // Try bool
        final boolValue = _prefs!.getBool(key);
        if (boolValue != null) return boolValue;

        // Try string list
        final stringListValue = _prefs!.getStringList(key);
        if (stringListValue != null) return stringListValue;
      }
      return null;
    } catch (e) {
      print('Error getting preference $key: $e');
      return null;
    }
  }

  Future<bool> removeUserPreference(String key) async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.remove(key);
    } catch (e) {
      print('Error removing preference $key: $e');
      return false;
    }
  }

  // Quiz progress
  Future<bool> saveQuizProgress(
    int quizId,
    Map<String, dynamic> progress,
  ) async {
    final key = 'quiz_progress_$quizId';
    return await saveUserPreference(key, progress);
  }

  Map<String, dynamic>? getQuizProgress(int quizId) {
    final key = 'quiz_progress_$quizId';
    return getUserPreference(key);
  }

  Future<bool> clearQuizProgress(int quizId) async {
    final key = 'quiz_progress_$quizId';
    return await removeUserPreference(key);
  }

  // Challenge attempts
  Future<bool> saveChallengeAttempts(int challengeId, int attempts) async {
    final key = 'challenge_attempts_$challengeId';
    return await saveUserPreference(key, attempts);
  }

  int? getChallengeAttempts(int challengeId) {
    final key = 'challenge_attempts_$challengeId';
    return getUserPreference(key);
  }

  Future<bool> clearChallengeAttempts(int challengeId) async {
    final key = 'challenge_attempts_$challengeId';
    return await removeUserPreference(key);
  }

  // User statistics
  Future<bool> saveUserStats(Map<String, dynamic> stats) async {
    return await saveUserPreference('user_stats', stats);
  }

  Map<String, dynamic>? getUserStats() {
    return getUserPreference('user_stats');
  }

  // App settings
  Future<bool> saveAppSettings(Map<String, dynamic> settings) async {
    return await saveUserPreference('app_settings', settings);
  }

  Map<String, dynamic>? getAppSettings() {
    return getUserPreference('app_settings');
  }

  // Cache management
  Future<bool> saveCache(String key, dynamic data, {Duration? expiry}) async {
    try {
      final cacheData = {
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
        'expiry': expiry?.inSeconds,
      };
      return await saveUserPreference('cache_$key', cacheData);
    } catch (e) {
      print('Error saving cache $key: $e');
      return false;
    }
  }

  dynamic getCache(String key) {
    try {
      final cacheData = getUserPreference('cache_$key');
      if (cacheData != null && cacheData is Map<String, dynamic>) {
        final timestamp = DateTime.parse(cacheData['timestamp']);
        final expiry = cacheData['expiry'] as int?;

        if (expiry != null) {
          final expiryDuration = Duration(seconds: expiry);
          if (DateTime.now().difference(timestamp) > expiryDuration) {
            // Cache expired
            removeUserPreference('cache_$key');
            return null;
          }
        }

        return cacheData['data'];
      }
      return null;
    } catch (e) {
      print('Error getting cache $key: $e');
      return null;
    }
  }

  Future<bool> clearCache(String key) async {
    return await removeUserPreference('cache_$key');
  }

  Future<bool> clearAllCache() async {
    if (!isInitialized) await init();
    try {
      final keys = _prefs!.getKeys().where((key) => key.startsWith('cache_'));
      for (final key in keys) {
        await _prefs!.remove(key);
      }
      return true;
    } catch (e) {
      print('Error clearing all cache: $e');
      return false;
    }
  }

  // Leaderboard methods
  Future<List<LeaderboardEntry>?> getLeaderboard() async {
    if (!isInitialized) await init();
    try {
      final leaderboardJson = _prefs!.getString('leaderboard');
      if (leaderboardJson == null) return null;

      final List<dynamic> data = jsonDecode(leaderboardJson);
      return data.map((entry) => LeaderboardEntry.fromJson(entry)).toList();
    } catch (e) {
      print('Error getting leaderboard: $e');
      return null;
    }
  }

  Future<bool> saveLeaderboard(List<LeaderboardEntry> entries) async {
    if (!isInitialized) await init();
    try {
      final data = entries.map((entry) => entry.toJson()).toList();
      return await _prefs!.setString('leaderboard', jsonEncode(data));
    } catch (e) {
      print('Error saving leaderboard: $e');
      return false;
    }
  }

  Future<bool> clearLeaderboard() async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.remove('leaderboard');
    } catch (e) {
      print('Error clearing leaderboard: $e');
      return false;
    }
  }

  // Clear all data
  Future<bool> clearAll() async {
    if (!isInitialized) await init();
    try {
      return await _prefs!.clear();
    } catch (e) {
      print('Error clearing all data: $e');
      return false;
    }
  }

  // Clear user-specific data
  Future<bool> clearUserData() async {
    if (!isInitialized) await init();
    try {
      final keys = _prefs!.getKeys().where(
        (key) =>
            key == AppConfig.userDataKey ||
            key == AppConfig.jwtTokenKey ||
            key.startsWith('quiz_progress_') ||
            key.startsWith('challenge_attempts_') ||
            key == 'user_stats',
      );

      for (final key in keys) {
        await _prefs!.remove(key);
      }
      return true;
    } catch (e) {
      print('Error clearing user data: $e');
      return false;
    }
  }

  // Get all keys (for debugging)
  Set<String> getAllKeys() {
    if (!isInitialized) return {};
    try {
      return _prefs!.getKeys();
    } catch (e) {
      print('Error getting all keys: $e');
      return {};
    }
  }

  // Check if key exists
  bool containsKey(String key) {
    if (!isInitialized) return false;
    try {
      return _prefs!.containsKey(key);
    } catch (e) {
      print('Error checking key $key: $e');
      return false;
    }
  }

  // Get storage statistics
  Map<String, dynamic> getStorageStats() {
    if (!isInitialized) return {};
    try {
      final keys = _prefs!.getKeys();
      final stats = <String, dynamic>{
        'total_keys': keys.length,
        'user_data_exists': containsKey(AppConfig.userDataKey),
        'token_exists': containsKey(AppConfig.jwtTokenKey),
        'theme_exists': containsKey(AppConfig.appThemeKey),
        'onboarding_completed': containsKey(AppConfig.onboardingCompletedKey),
        'quiz_progress_keys': keys
            .where((k) => k.startsWith('quiz_progress_'))
            .length,
        'challenge_attempt_keys': keys
            .where((k) => k.startsWith('challenge_attempts_'))
            .length,
        'cache_keys': keys.where((k) => k.startsWith('cache_')).length,
      };
      return stats;
    } catch (e) {
      print('Error getting storage stats: $e');
      return {};
    }
  }
}

// Global instance
final localStorage = LocalStorageService();
