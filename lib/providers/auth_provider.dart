import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated =>
      _currentUser != null && _currentUser!.isAuthenticated;
  bool get hasError => _error != null;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _setLoading(true);
    try {
      final user = localStorage.getUser();
      final token = localStorage.getToken();

      if (user != null && token != null) {
        _currentUser = user.copyWith(token: token);
        _error = null;
      } else {
        _currentUser = null;
      }
    } catch (e) {
      _error = 'Failed to initialize authentication: $e';
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  // Login with vulnerable endpoint (for learning)
  Future<bool> vulnerableLogin(String username, String password) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await ApiService().vulnerableLogin(username, password);

      if (result['success'] == true) {
        final user = result['user'] as User;
        final token = result['token'] as String;

        // Save to local storage
        await localStorage.saveUser(user);
        await localStorage.saveToken(token);

        _currentUser = user.copyWith(token: token);
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Handle network errors gracefully
      if (e.toString().contains('Network connection error') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        _error =
            'Network connection error. Please check your internet connection or try demo mode.';

        // For demo purposes, allow login with demo credentials
        if (username == 'demo_user' && password == 'password123') {
          final demoUser = User(
            id: 1,
            username: 'demo_user',
            email: 'demo@example.com',
            points: 100,
            level: 1,
            badges: [],
            createdAt: DateTime.now(),
            token: 'demo_token',
          );

          await localStorage.saveUser(demoUser);
          await localStorage.saveToken('demo_token');

          _currentUser = demoUser;
          notifyListeners();
          return true;
        }
      } else {
        _error = 'Login error: $e';
      }
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login with secure endpoint
  Future<bool> secureLogin(String username, String password) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await ApiService().secureLogin(username, password);

      if (result['success'] == true) {
        final user = result['user'] as User;
        final token = result['token'] as String;

        // Save to local storage
        await localStorage.saveUser(user);
        await localStorage.saveToken(token);

        _currentUser = user.copyWith(token: token);
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Handle network errors gracefully
      if (e.toString().contains('Network connection error') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused') ||
          e.toString().contains('503')) {
        _error =
            'Network connection error. Please check your internet connection or try demo mode.';

        // For demo purposes, allow login with demo credentials
        if (username == 'demo_user' && password == 'password123') {
          final demoUser = User(
            id: 1,
            username: 'demo_user',
            email: 'demo@example.com',
            points: 100,
            level: 1,
            badges: [],
            createdAt: DateTime.now(),
            token: 'demo_token',
          );

          await localStorage.saveUser(demoUser);
          await localStorage.saveToken('demo_token');

          _currentUser = demoUser;
          notifyListeners();
          return true;
        }
      } else {
        _error = 'Login error: $e';
      }
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register with vulnerable endpoint (for learning)
  Future<bool> vulnerableRegister(
    String username,
    String email,
    String password,
  ) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await ApiService().vulnerableRegister(
        username,
        email,
        password,
      );

      if (result['success'] == true) {
        // Auto login after registration
        return await vulnerableLogin(username, password);
      } else {
        _error = 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Registration error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register with secure endpoint
  Future<bool> secureRegister(
    String username,
    String email,
    String password,
  ) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await ApiService().secureRegister(
        username,
        email,
        password,
      );

      if (result['success'] == true) {
        // Auto login after registration
        return await secureLogin(username, password);
      } else {
        _error = result['error'] ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Registration error: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    try {
      await localStorage.clearUserData();
      _currentUser = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Logout error: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Update user points
  Future<void> updateUserPoints(int points) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.addPoints(points);
      _currentUser = updatedUser;

      // Save to local storage
      await localStorage.saveUser(updatedUser);

      notifyListeners();
    } catch (e) {
      _error = 'Error updating user points: $e';
      notifyListeners();
    }
  }

  // Add badge to user
  Future<void> addBadge(String badgeName) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.addBadge(badgeName);
      _currentUser = updatedUser;

      // Save to local storage
      await localStorage.saveUser(updatedUser);

      notifyListeners();
    } catch (e) {
      _error = 'Error adding badge: $e';
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Static method to access provider
  static AuthProvider of(BuildContext context) {
    return Provider.of<AuthProvider>(context, listen: false);
  }
}
