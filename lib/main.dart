import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/shoes/providers/shoe_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ShoeProvider()),
      ],
      child: const ShoeSphereApp(),
    ),
  );
}

class ShoeSphereApp extends StatefulWidget {
  const ShoeSphereApp({super.key});

  @override
  State<ShoeSphereApp> createState() => _ShoeSphereAppState();
}

class _ShoeSphereAppState extends State<ShoeSphereApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    // Handle the initial link if the app was launched from a deep link
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (_) {}

    // Listen for links while the app is running (e.g. user clicks a link 
    // while the app is in background)
    _appLinks.uriLinkStream.listen((Uri uri) {
      _handleDeepLink(uri);
    });
  }

  void _handleDeepLink(Uri uri) {
    final path = uri.path;

    // Password reset confirm deep link
    if (path.contains('/password-reset-confirm/')) {
      final token = path.split('/password-reset-confirm/').last;
      if (token.isNotEmpty) {
        AppRouter.router.go('/reset-password?token=$token');
      }
    }
    // Email verification deep link
    else if (path.contains('/verify/')) {
      final token = path.split('/verify/').last;
      if (token.isNotEmpty) {
        AppRouter.router.go('/verify-email?token=$token');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ShoeSphere',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
