import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/shoes/presentation/screens/home_screen.dart';
import '../../features/shoes/presentation/screens/shoe_detail_screen.dart';
import '../../features/shoes/presentation/screens/add_edit_shoe_screen.dart';
import '../../features/main/presentation/screens/main_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    // Intercept deep links from Railway backend and map to in-app routes
    redirect: (context, state) {
      final path = state.uri.path;

      // Deep link: password-reset-confirm
      // URL: https://...railway.app/api/v1/auth/password-reset-confirm/{token}
      if (path.startsWith('/api/v1/auth/password-reset-confirm/')) {
        final token = path.split('/').last;
        return '/reset-password?token=$token';
      }

      // Deep link: email verification
      // URL: https://...railway.app/api/v1/auth/verify/{token}
      if (path.startsWith('/api/v1/auth/verify/')) {
        final token = path.split('/').last;
        return '/verify-email?token=$token';
      }

      return null; // No redirect
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) {
           final token = state.uri.queryParameters['token'];
           return EmailVerificationScreen(token: token);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          return ResetPasswordScreen(token: token);
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/shoes/add',
        builder: (context, state) => const AddEditShoeScreen(),
      ),
      GoRoute(
        path: '/shoes/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ShoeDetailScreen(shoeUid: id);
        },
      ),
      GoRoute(
        path: '/shoes/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AddEditShoeScreen(shoeUid: id);
        },
      ),
      // Catch-all for deep link paths that arrive before redirect processes
      GoRoute(
        path: '/api/v1/auth/password-reset-confirm/:token',
        redirect: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return '/reset-password?token=$token';
        },
      ),
      GoRoute(
        path: '/api/v1/auth/verify/:token',
        redirect: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return '/verify-email?token=$token';
        },
      ),
    ],
  );
}
