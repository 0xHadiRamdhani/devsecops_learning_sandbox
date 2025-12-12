import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/quiz/quiz_list_screen.dart';
import '../screens/quiz/quiz_detail_screen.dart';
import '../screens/quiz/quiz_result_screen.dart';
import '../screens/challenge/challenge_list_screen.dart';
import '../screens/challenge/challenge_detail_screen.dart';
import '../screens/challenge/challenge_result_screen.dart';
import '../models/challenge.dart';
import '../screens/leaderboard/leaderboard_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../providers/auth_provider.dart';

// Route names
class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String quizzes = '/dashboard/quizzes';
  static const String quizDetail = '/dashboard/quizzes/:id';
  static const String quizResult = '/dashboard/quizzes/result/:id';
  static const String challenges = '/dashboard/challenges';
  static const String challengeDetail = '/dashboard/challenges/:id';
  static const String challengeResult = '/dashboard/challenges/:id/result';
  static const String leaderboard = '/dashboard/leaderboard';
  static const String profile = '/dashboard/profile';
  static const String settings = '/dashboard/settings';
}

// Route parameters
class RouteParams {
  static const String quizId = 'id';
  static const String challengeId = 'id';
  static const String resultId = 'id';
}

// Custom page transitions
CustomTransitionPage<T> _buildPageWithTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
  String? name,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
  );
}

// Route guards
String? _authRedirect(BuildContext context, GoRouterState state) {
  final authProvider = AuthProvider.of(context);
  final isAuthenticated = authProvider.isAuthenticated;

  // If user is authenticated and trying to access auth screens, redirect to dashboard
  if (isAuthenticated &&
      (state.matchedLocation == '/login' ||
          state.matchedLocation == '/register')) {
    return '/dashboard';
  }

  // If user is not authenticated and trying to access protected screens, redirect to login
  if (!isAuthenticated &&
      state.matchedLocation != '/login' &&
      state.matchedLocation != '/register' &&
      state.matchedLocation != '/splash' &&
      state.matchedLocation != '/onboarding') {
    return '/login';
  }

  return null;
}

// Main router configuration
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: true,
  routes: [
    // Splash Screen
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      pageBuilder: (context, state) => _buildPageWithTransition(
        context: context,
        state: state,
        child: const SplashScreen(),
      ),
    ),

    // Onboarding Screen
    GoRoute(
      path: AppRoutes.onboarding,
      name: 'onboarding',
      pageBuilder: (context, state) => _buildPageWithTransition(
        context: context,
        state: state,
        child: const OnboardingScreen(),
      ),
    ),

    // Authentication Routes
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => _buildPageWithTransition(
        context: context,
        state: state,
        child: const LoginScreen(),
      ),
    ),

    GoRoute(
      path: '/register',
      name: 'register',
      pageBuilder: (context, state) => _buildPageWithTransition(
        context: context,
        state: state,
        child: const RegisterScreen(),
      ),
    ),

    // Main App Routes (Protected)
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      pageBuilder: (context, state) => _buildPageWithTransition(
        context: context,
        state: state,
        child: const DashboardScreen(),
      ),
      routes: [
        // Quiz Routes
        GoRoute(
          path: 'quizzes',
          name: 'quizzes',
          pageBuilder: (context, state) => _buildPageWithTransition(
            context: context,
            state: state,
            child: const QuizListScreen(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              name: 'quiz-detail',
              pageBuilder: (context, state) {
                final quizId = int.parse(
                  state.pathParameters[RouteParams.quizId]!,
                );
                return _buildPageWithTransition(
                  context: context,
                  state: state,
                  child: QuizDetailScreen(quizId: quizId),
                );
              },
            ),
            GoRoute(
              path: 'result/:id',
              name: 'quiz-result',
              pageBuilder: (context, state) {
                final resultId = int.parse(
                  state.pathParameters[RouteParams.resultId]!,
                );
                return _buildPageWithTransition(
                  context: context,
                  state: state,
                  child: QuizResultScreen(resultId: resultId),
                );
              },
            ),
          ],
        ),

        // Challenge Routes
        GoRoute(
          path: 'challenges',
          name: 'challenges',
          pageBuilder: (context, state) => _buildPageWithTransition(
            context: context,
            state: state,
            child: const ChallengeListScreen(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              name: 'challenge-detail',
              pageBuilder: (context, state) {
                final challengeId = int.parse(
                  state.pathParameters[RouteParams.challengeId]!,
                );
                return _buildPageWithTransition(
                  context: context,
                  state: state,
                  child: ChallengeDetailScreen(challengeId: challengeId),
                );
              },
            ),
            GoRoute(
              path: ':id/result',
              name: 'challenge-result',
              pageBuilder: (context, state) {
                final challengeId = int.parse(
                  state.pathParameters[RouteParams.challengeId]!,
                );
                final extra = state.extra as Map<String, dynamic>?;

                if (extra == null) {
                  return _buildPageWithTransition(
                    context: context,
                    state: state,
                    child: const Scaffold(
                      body: Center(child: Text('Invalid result data')),
                    ),
                  );
                }

                return _buildPageWithTransition(
                  context: context,
                  state: state,
                  child: ChallengeResultScreen(
                    challenge: extra['challenge'] as Challenge,
                    isSuccess: extra['isSuccess'] as bool,
                    userPayload: extra['userPayload'] as String,
                    pointsEarned: extra['pointsEarned'] as int,
                  ),
                );
              },
            ),
          ],
        ),

        // Leaderboard Route
        GoRoute(
          path: 'leaderboard',
          name: 'leaderboard',
          pageBuilder: (context, state) => _buildPageWithTransition(
            context: context,
            state: state,
            child: const LeaderboardScreen(),
          ),
        ),

        // Profile Route
        GoRoute(
          path: 'profile',
          name: 'profile',
          pageBuilder: (context, state) => _buildPageWithTransition(
            context: context,
            state: state,
            child: const ProfileScreen(),
          ),
        ),

        // Settings Route
        GoRoute(
          path: 'settings',
          name: 'settings',
          pageBuilder: (context, state) => _buildPageWithTransition(
            context: context,
            state: state,
            child: const SettingsScreen(),
          ),
        ),
      ],
    ),
  ],
  redirect: _authRedirect,
  errorBuilder: (context, state) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.message ?? 'Unknown error',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    );
  },
);

// Navigation helpers
extension AppRouterExtension on BuildContext {
  void goToLogin() => go('/login');
  void goToRegister() => go('/register');
  void goToDashboard() => go('/dashboard');
  void goToQuizzes() => go('/dashboard/quizzes');
  void goToQuizDetail(int id) => go('/dashboard/quizzes/$id');
  void goToQuizResult(int id) => go('/dashboard/quizzes/result/$id');
  void goToChallenges() => go('/dashboard/challenges');
  void goToChallengeDetail(int id) => go('/dashboard/challenges/$id');
  void goToLeaderboard() => go('/dashboard/leaderboard');
  void goToProfile() => go('/dashboard/profile');
  void goToSettings() => go('/dashboard/settings');
  void goToOnboarding() => go('/onboarding');
  void goToSplash() => go('/splash');

  void pushToLogin() => push('/login');
  void pushToRegister() => push('/register');
  void pushToDashboard() => push('/dashboard');
  void pushToQuizzes() => push('/dashboard/quizzes');
  void pushToQuizDetail(int id) => push('/dashboard/quizzes/$id');
  void pushToQuizResult(int id) => push('/dashboard/quizzes/result/$id');
  void pushToChallenges() => push('/dashboard/challenges');
  void pushToChallengeDetail(int id) => push('/dashboard/challenges/$id');
  void pushToLeaderboard() => push('/dashboard/leaderboard');
  void pushToProfile() => push('/dashboard/profile');
  void pushToSettings() => push('/dashboard/settings');
}

// Route parameter helpers
extension RouteParamsExtension on GoRouterState {
  int? get quizId {
    final id = pathParameters[RouteParams.quizId];
    return id != null ? int.tryParse(id) : null;
  }

  int? get challengeId {
    final id = pathParameters[RouteParams.challengeId];
    return id != null ? int.tryParse(id) : null;
  }

  int? get resultId {
    final id = pathParameters[RouteParams.resultId];
    return id != null ? int.tryParse(id) : null;
  }
}

// Deep linking support
class DeepLinkHandler {
  static const String scheme = 'devsecops';
  static const String host = 'learning.app';

  static Uri? handleDeepLink(String? url) {
    if (url == null) return null;

    try {
      final uri = Uri.parse(url);
      if (uri.scheme == scheme && uri.host == host) {
        return uri;
      }
      return null;
    } catch (e) {
      print('Error parsing deep link: $e');
      return null;
    }
  }

  static String? getRouteFromDeepLink(Uri deepLink) {
    final path = deepLink.path;

    // Map deep link paths to app routes
    final routeMap = {
      '/dashboard': '/dashboard',
      '/quizzes': '/dashboard/quizzes',
      '/challenges': '/dashboard/challenges',
      '/leaderboard': '/dashboard/leaderboard',
      '/profile': '/dashboard/profile',
      '/settings': '/dashboard/settings',
    };

    return routeMap[path];
  }
}

// Navigation state management
class NavigationState {
  static final NavigationState _instance = NavigationState._internal();
  factory NavigationState() => _instance;
  NavigationState._internal();

  String? _previousRoute;
  String? _currentRoute;

  void updateRoute(String? route) {
    _previousRoute = _currentRoute;
    _currentRoute = route;
  }

  String? get previousRoute => _previousRoute;
  String? get currentRoute => _currentRoute;

  bool get canGoBack => _previousRoute != null;

  void clear() {
    _previousRoute = null;
    _currentRoute = null;
  }
}

// Route observers
class AppRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    NavigationState().updateRoute(route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    NavigationState().updateRoute(previousRoute?.settings.name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    NavigationState().updateRoute(newRoute?.settings.name);
  }
}

// Bottom navigation configuration
class BottomNavConfig {
  static const List<BottomNavigationBarItem> items = [
    BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quizzes'),
    BottomNavigationBarItem(icon: Icon(Icons.security), label: 'Challenges'),
    BottomNavigationBarItem(
      icon: Icon(Icons.leaderboard),
      label: 'Leaderboard',
    ),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ];

  static const List<String> routes = [
    '/dashboard',
    '/dashboard/quizzes',
    '/dashboard/challenges',
    '/dashboard/leaderboard',
    '/dashboard/profile',
  ];

  static int getIndexFromRoute(String route) {
    return routes.indexOf(route);
  }

  static String getRouteFromIndex(int index) {
    if (index >= 0 && index < routes.length) {
      return routes[index];
    }
    return AppRoutes.dashboard;
  }
}
