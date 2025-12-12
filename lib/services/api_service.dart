import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/user.dart';
import '../models/quiz.dart';
import '../models/challenge.dart';
import '../models/leaderboard.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Base headers
  Map<String, String> get _headers {
    return {'Content-Type': 'application/json', 'Accept': 'application/json'};
  }

  // Headers with authentication
  Map<String, String> get _authHeaders {
    final headers = Map<String, String>.from(_headers);
    final token = _getAuthToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Get auth token from local storage
  String? _getAuthToken() {
    // This will be implemented when we add local storage service
    // For now, return null
    return null;
  }

  // Generic HTTP methods
  Future<http.Response> _get(String endpoint, {bool useAuth = false}) async {
    try {
      final response = await http
          .get(
            Uri.parse(AppConfig.getApiUrl(endpoint)),
            headers: useAuth ? _authHeaders : _headers,
          )
          .timeout(const Duration(seconds: AppConfig.apiTimeout));

      return response;
    } on SocketException {
      // Return mock response for offline mode
      return http.Response(
        '{"error": "Network connection error", "offline": true}',
        503,
      );
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }

  Future<http.Response> _post(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConfig.getApiUrl(endpoint)),
            headers: useAuth ? _authHeaders : _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: AppConfig.apiTimeout));

      return response;
    } on SocketException {
      // Return mock response for offline mode
      return http.Response(
        '{"error": "Network connection error", "offline": true}',
        503,
      );
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }

  Future<http.Response> _put(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = false,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse(AppConfig.getApiUrl(endpoint)),
            headers: useAuth ? _authHeaders : _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: AppConfig.apiTimeout));

      return response;
    } on SocketException {
      // Return mock response for offline mode
      return http.Response(
        '{"error": "Network connection error", "offline": true}',
        503,
      );
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }

  Future<http.Response> _delete(String endpoint, {bool useAuth = false}) async {
    try {
      final response = await http
          .delete(
            Uri.parse(AppConfig.getApiUrl(endpoint)),
            headers: useAuth ? _authHeaders : _headers,
          )
          .timeout(const Duration(seconds: AppConfig.apiTimeout));

      return response;
    } on SocketException {
      // Return mock response for offline mode
      return http.Response(
        '{"error": "Network connection error", "offline": true}',
        503,
      );
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('Request failed: $e');
    }
  }

  // Vulnerable endpoints for learning
  Future<Map<String, dynamic>> vulnerableLogin(
    String username,
    String password,
  ) async {
    try {
      final response = await _post('/vulnerable/login', {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'token': data['token'],
            'user': User.fromJson(data['user']),
          };
        }
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors gracefully
      if (e.toString().contains('Network connection error') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        // Return demo user for offline mode
        if (username == 'demo_user' && password == 'password123') {
          return {
            'success': true,
            'token': 'demo_token',
            'user': User(
              id: 1,
              username: 'demo_user',
              email: 'demo@example.com',
              points: 100,
              level: 1,
              badges: [],
              createdAt: DateTime.now(),
              token: 'demo_token',
            ),
          };
        }
        return {
          'success': false,
          'message': 'Network connection error. Using demo mode.',
        };
      }
      throw Exception('Login error: $e');
    }
  }

  Future<Map<String, dynamic>> vulnerableRegister(
    String username,
    String email,
    String password,
  ) async {
    try {
      final response = await _post('/vulnerable/register', {
        'username': username,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': data['success'] ?? false, 'id': data['id']};
      } else {
        throw Exception('Registration failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Registration error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> vulnerableGetUsers({
    String? id,
    String? username,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (id != null) queryParams['id'] = id;
      if (username != null) queryParams['username'] = username;

      final queryString = queryParams.isNotEmpty
          ? '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}'
          : '';

      final response = await _get('/vulnerable/users$queryString');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception('Failed to get users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Get users error: $e');
    }
  }

  Future<Map<String, dynamic>> vulnerablePostComment(
    int userId,
    String content,
  ) async {
    try {
      final response = await _post('/vulnerable/comments', {
        'user_id': userId,
        'content': content,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': data['success'] ?? false, 'id': data['id']};
      } else {
        throw Exception('Failed to post comment: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Post comment error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> vulnerableGetComments() async {
    try {
      final response = await _get('/vulnerable/comments');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception('Failed to get comments: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Get comments error: $e');
    }
  }

  // Secure endpoints
  Future<Map<String, dynamic>> secureRegister(
    String username,
    String email,
    String password,
  ) async {
    try {
      final response = await _post('/secure/register', {
        'username': username,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': data['success'] ?? false, 'id': data['id']};
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        throw Exception(data['error'] ?? 'Registration failed');
      } else {
        throw Exception('Registration failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Registration error: $e');
    }
  }

  Future<Map<String, dynamic>> secureLogin(
    String username,
    String password,
  ) async {
    try {
      final response = await _post('/secure/login', {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'token': data['token'],
            'user': User.fromJson(data['user']),
          };
        }
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      } else if (response.statusCode == 401) {
        final data = jsonDecode(response.body);
        throw Exception(data['error'] ?? 'Invalid credentials');
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors gracefully
      if (e.toString().contains('Network connection error') ||
          e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        // Return demo user for offline mode
        if (username == 'demo_user' && password == 'password123') {
          return {
            'success': true,
            'token': 'demo_token',
            'user': User(
              id: 1,
              username: 'demo_user',
              email: 'demo@example.com',
              points: 100,
              level: 1,
              badges: [],
              createdAt: DateTime.now(),
              token: 'demo_token',
            ),
          };
        }
        return {
          'success': false,
          'message': 'Network connection error. Using demo mode.',
        };
      }
      throw Exception('Login error: $e');
    }
  }

  Future<List<User>> secureGetUsers({int? id, String? username}) async {
    try {
      final queryParams = <String, String>{};
      if (id != null) queryParams['id'] = id.toString();
      if (username != null) queryParams['username'] = username;

      final queryString = queryParams.isNotEmpty
          ? '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}'
          : '';

      final response = await _get('/secure/users$queryString', useAuth: true);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<User>.from(data.map((user) => User.fromJson(user)));
      } else {
        throw Exception('Failed to get users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Get users error: $e');
    }
  }

  // Quiz endpoints
  Future<List<Quiz>> getQuizzes() async {
    try {
      final response = await _get('/quizzes');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Quiz>.from(data.map((quiz) => Quiz.fromJson(quiz)));
      } else {
        throw Exception('Failed to get quizzes: ${response.statusCode}');
      }
    } catch (e) {
      // Return demo quizzes when network is unavailable
      return _getDemoQuizzes();
    }
  }

  Future<Quiz> getQuiz(int id) async {
    try {
      final response = await _get('/quizzes/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Quiz.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Quiz not found');
      } else {
        throw Exception('Failed to get quiz: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Get quiz error: $e');
    }
  }

  Future<Map<String, dynamic>> submitQuizResult(
    int userId,
    int quizId,
    int score,
  ) async {
    try {
      final response = await _post('/quiz-results', {
        'user_id': userId,
        'quiz_id': quizId,
        'score': score,
      }, useAuth: true);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': data['success'] ?? false, 'id': data['id']};
      } else {
        throw Exception('Failed to submit quiz result: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Submit quiz result error: $e');
    }
  }

  // Challenge endpoints
  Future<List<Challenge>> getChallenges() async {
    try {
      final response = await _get('/challenges');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Challenge>.from(
          data.map((challenge) => Challenge.fromJson(challenge)),
        );
      } else {
        throw Exception('Failed to get challenges: ${response.statusCode}');
      }
    } catch (e) {
      // Return demo challenges when network is unavailable
      return _getDemoChallenges();
    }
  }

  // Get specific challenge by ID
  Future<Challenge> getChallenge(int id) async {
    try {
      final response = await _get('/challenges/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Challenge.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Challenge not found');
      } else {
        throw Exception('Failed to get challenge: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Get challenge error: $e');
    }
  }

  // Leaderboard endpoints
  Future<LeaderboardData> getLeaderboard() async {
    try {
      final response = await _get('/leaderboard');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return LeaderboardData(
          entries: List<LeaderboardEntry>.from(
            data.map((entry) => LeaderboardEntry.fromJson(entry)),
          ),
          totalUsers: data.length,
          currentUserRank: 0, // Will be updated when we have auth
          currentUserPoints: 0,
          lastUpdated: DateTime.now(),
        );
      } else {
        throw Exception('Failed to get leaderboard: ${response.statusCode}');
      }
    } catch (e) {
      // Return demo leaderboard when network is unavailable
      return _getDemoLeaderboard();
    }
  }

  // Update user score
  Future<void> updateUserScore(int userId, int newScore) async {
    try {
      final response = await _put('/users/$userId/score', {
        'score': newScore,
      }, useAuth: true);

      if (response.statusCode != 200) {
        throw Exception('Failed to update user score: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update user score: $e');
    }
  }

  // Health check
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await _get('/health');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Health check failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Health check error: $e');
    }
  }

  // Error handling
  String handleError(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred';
  }

  // Retry mechanism
  Future<T> retry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        return await operation();
      } catch (e) {
        if (i == maxRetries - 1) {
          throw e;
        }
        await Future.delayed(Duration(seconds: i + 1));
      }
    }
    throw Exception('Max retries exceeded');
  }

  // Demo data methods for offline mode
  List<Quiz> _getDemoQuizzes() {
    return [
      Quiz(
        id: 1,
        title: 'SQL Injection Basics',
        description:
            'Learn about SQL injection vulnerabilities and how to prevent them',
        category: 'Database Security',
        difficulty: 'Beginner',
        questions: [
          Question(
            question: 'What is SQL Injection?',
            options: [
              'A type of attack that inserts malicious SQL code',
              'A database optimization technique',
              'A method for encrypting data',
              'A type of network protocol',
            ],
            correct: 0,
            explanation:
                'SQL Injection is a code injection technique that exploits security vulnerabilities in database queries.',
          ),
          Question(
            question:
                'Which of the following is a common SQL Injection payload?',
            options: [
              '\'; DROP TABLE users; --',
              'SELECT * FROM users',
              'INSERT INTO users VALUES',
              'UPDATE users SET',
            ],
            correct: 0,
            explanation:
                'This payload attempts to end the original query and execute a DROP TABLE command.',
          ),
        ],
        points: 50,
        createdAt: DateTime.now(),
      ),
      Quiz(
        id: 2,
        title: 'XSS Prevention',
        description:
            'Understanding Cross-Site Scripting and prevention methods',
        category: 'Web Security',
        difficulty: 'Intermediate',
        questions: [
          Question(
            question: 'What does XSS stand for?',
            options: [
              'Cross-Site Scripting',
              'eXtended Security System',
              'XML Security Standard',
              'eXternal Security Scanner',
            ],
            correct: 0,
            explanation:
                'XSS stands for Cross-Site Scripting, a vulnerability that allows attackers to inject malicious scripts.',
          ),
        ],
        points: 75,
        createdAt: DateTime.now(),
      ),
    ];
  }

  List<Challenge> _getDemoChallenges() {
    return [
      Challenge(
        id: 1,
        title: 'SQL Injection Challenge',
        description:
            'Find and exploit the SQL injection vulnerability in the login form',
        vulnerabilityType: 'sql_injection',
        difficulty: 'Easy',
        points: 100,
        vulnerableCode:
            "SELECT * FROM users WHERE username = '\$username' AND password = '\$password'",
        expectedPayload: 'admin\' OR \'1\'=\'1',
        fixCode: "SELECT * FROM users WHERE username = ? AND password = ?",
        hints: [
          'Try using special characters in the username field',
          'Think about how the query might be constructed',
          'What happens if you input quotes?',
        ],
        learningObjective:
            'Understanding SQL injection vulnerabilities and how to prevent them',
        createdAt: DateTime.now(),
      ),
      Challenge(
        id: 2,
        title: 'XSS Challenge',
        description: 'Inject a script that shows an alert popup',
        vulnerabilityType: 'xss',
        difficulty: 'Medium',
        points: 150,
        vulnerableCode: "echo '<div>' . \$_GET['input'] . '</div>';",
        expectedPayload: '<script>alert("XSS")</script>',
        fixCode: "echo '<div>' . htmlspecialchars(\$_GET['input']) . '</div>';",
        hints: [
          'Look for input fields that display user input',
          'Try using script tags',
          'Remember to close your tags properly',
        ],
        learningObjective:
            'Understanding Cross-Site Scripting vulnerabilities and input sanitization',
        createdAt: DateTime.now(),
      ),
    ];
  }

  LeaderboardData _getDemoLeaderboard() {
    return LeaderboardData(
      entries: [
        LeaderboardEntry(
          id: 1,
          username: 'demo_user',
          points: 100,
          level: 1,
          badges: [],
        ),
        LeaderboardEntry(
          id: 2,
          username: 'security_expert',
          points: 250,
          level: 2,
          badges: ['SQL Master', 'XSS Hunter'],
        ),
        LeaderboardEntry(
          id: 3,
          username: 'cyber_ninja',
          points: 200,
          level: 2,
          badges: ['Quick Learner'],
        ),
      ],
      totalUsers: 3,
      currentUserRank: 1,
      currentUserPoints: 100,
      lastUpdated: DateTime.now(),
    );
  }
}
