import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppConfig {
  // API Configuration
  static const String baseUrl = kDebugMode
      ? 'http://localhost:3000/api'
      : 'https://your-production-api.com/api';

  // Vulnerable endpoints for learning
  static const String vulnerableBaseUrl = kDebugMode
      ? 'http://localhost:3000/api/vulnerable'
      : 'https://your-production-api.com/api/vulnerable';

  // Secure endpoints
  static const String secureBaseUrl = kDebugMode
      ? 'http://localhost:3000/api/secure'
      : 'https://your-production-api.com/api/secure';

  // API Endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String usersEndpoint = '/users';
  static const String quizzesEndpoint = '/quizzes';
  static const String challengesEndpoint = '/challenges';
  static const String leaderboardEndpoint = '/leaderboard';
  static const String quizResultsEndpoint = '/quiz-results';
  static const String commentsEndpoint = '/comments';
  static const String healthEndpoint = '/health';

  // App Configuration
  static const String appName = 'DevSecOps Learning Sandbox';
  static const String appVersion = '1.0.0';
  static const int apiTimeout = 30; // seconds
  static const int maxRetryAttempts = 3;

  // Gamification Settings
  static const int pointsPerCorrectAnswer = 10;
  static const int pointsPerChallenge = 50;
  static const int pointsPerLevel = 100;
  static const int dailyLoginBonus = 5;
  static const int streakBonusMultiplier = 2;

  // Challenge Settings
  static const int maxHintUsage = 3;
  static const int maxAttemptsPerChallenge = 5;
  static const int challengeTimeout = 300; // 5 minutes

  // Cache Settings
  static const int cacheExpiryMinutes = 60;
  static const int leaderboardUpdateInterval = 300; // 5 minutes

  // Security Settings
  static const String jwtTokenKey = 'devsecops_jwt_token';
  static const String userDataKey = 'devsecops_user_data';
  static const String appThemeKey = 'devsecops_app_theme';
  static const String onboardingCompletedKey = 'devsecops_onboarding_completed';

  // Error Messages
  static const String networkError =
      'Network connection error. Please check your internet connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String authenticationError =
      'Authentication failed. Please login again.';
  static const String validationError =
      'Please check your input and try again.';
  static const String timeoutError = 'Request timed out. Please try again.';

  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String registrationSuccess = 'Registration successful!';
  static const String quizCompletedSuccess = 'Quiz completed successfully!';
  static const String challengeCompletedSuccess =
      'Challenge completed successfully!';
  static const String levelUpSuccess = 'Congratulations! You\'ve leveled up!';

  // Validation Rules
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

  // UI Settings
  static const double defaultPadding = 16.0;
  static const double defaultMargin = 16.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  static const int maxLines = 3;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackBarDuration = Duration(seconds: 3);

  // Feature Flags
  static const bool enableVulnerableEndpoints = true;
  static const bool enableSecureEndpoints = true;
  static const bool enableGamification = true;
  static const bool enableLeaderboard = true;
  static const bool enableChallenges = true;
  static const bool enableQuizzes = true;
  static const bool enableDarkMode = true;
  static const bool enableAnimations = true;
  static const bool enableOfflineMode = false; // Future feature

  // Analytics (Future feature)
  static const bool enableAnalytics = false;
  static const String analyticsApiKey = '';

  // Debug Settings
  static const bool enableDebugMode = kDebugMode;
  static const bool enableVerboseLogging = kDebugMode;
  static const bool enableMockData = kDebugMode;
  static const bool skipAuthentication = false; // For development only

  // API Response Codes
  static const int successCode = 200;
  static const int createdCode = 201;
  static const int badRequestCode = 400;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int conflictCode = 409;
  static const int serverErrorCode = 500;

  // Helper methods
  static String getApiUrl(String endpoint) {
    return baseUrl + endpoint;
  }

  static String getVulnerableApiUrl(String endpoint) {
    return vulnerableBaseUrl + endpoint;
  }

  static String getSecureApiUrl(String endpoint) {
    return secureBaseUrl + endpoint;
  }

  static bool isValidEmail(String email) {
    return RegExp(emailRegex).hasMatch(email);
  }

  static bool isValidUsername(String username) {
    return username.length >= minUsernameLength &&
        username.length <= maxUsernameLength &&
        RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username);
  }

  static bool isValidPassword(String password) {
    return password.length >= minPasswordLength &&
        password.length <= maxPasswordLength;
  }

  static String formatPoints(int points) {
    if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }

  static String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  static String getDifficultyLabel(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 'Easy';
      case 'medium':
        return 'Medium';
      case 'hard':
        return 'Hard';
      case 'expert':
        return 'Expert';
      default:
        return 'Unknown';
    }
  }

  static Color getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF4CAF50); // Green
      case 'medium':
        return const Color(0xFFFF9800); // Orange
      case 'hard':
        return const Color(0xFFF44336); // Red
      case 'expert':
        return const Color(0xFF9C27B0); // Purple
      default:
        return const Color(0xFF757575); // Grey
    }
  }

  static String getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'sql_injection':
        return '🗃️';
      case 'xss':
        return '🌐';
      case 'authentication':
        return '🔐';
      case 'password_security':
        return '🔑';
      case 'session_management':
        return '📊';
      case 'input_validation':
        return '✅';
      default:
        return '📚';
    }
  }

  static String getBadgeIcon(String badge) {
    switch (badge.toLowerCase()) {
      case 'first_steps':
        return '🎯';
      case 'bug_hunter':
        return '🐛';
      case 'security_expert':
        return '🛡️';
      case 'speed_demon':
        return '⚡';
      case 'perfectionist':
        return '💯';
      case 'streak_master':
        return '🔥';
      default:
        return '🏆';
    }
  }
}
