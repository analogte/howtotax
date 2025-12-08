import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'providers/tax_provider.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'screens/cover_screen.dart';
import 'screens/home_screen.dart';
import 'screens/calculator_screen.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await StorageService.init();
  await NotificationService.init();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const HowToTaxApp());
}

/// Main App Widget
class HowToTaxApp extends StatelessWidget {
  const HowToTaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TaxProvider()..init(),
        ),
      ],
      child: MaterialApp(
        title: 'HowToTax',
        debugShowCheckedModeBanner: false,

        // Theme
        theme: AppTheme.lightTheme,

        // Start with AppNavigator
        home: const AppNavigator(),

        // Routes
        routes: {
          '/home': (context) => const HomeScreen(),
          '/calculator': (context) => const CalculatorScreen(),
        },
      ),
    );
  }
}

/// Main navigation controller
/// Handles transition between cover and main app
class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<AppNavigator> {
  bool _showCover = true;

  @override
  void initState() {
    super.initState();
    // Check if first launch
    _checkFirstLaunch();
  }

  void _checkFirstLaunch() {
    final isFirstLaunch = StorageService.isFirstLaunch();
    if (!isFirstLaunch) {
      // Skip cover for returning users (optional)
      // setState(() => _showCover = false);
    }
  }

  void _startApp() {
    StorageService.setFirstLaunchDone();
    setState(() => _showCover = false);
  }

  void _startWithTutorial() {
    StorageService.setFirstLaunchDone();
    setState(() => _showCover = false);
    // Navigate to calculator with tutorial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CalculatorScreen(startWithTutorial: true),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            )),
            child: child,
          ),
        );
      },
      child: _showCover
          ? CoverScreen(
              key: const ValueKey('cover'),
              onStart: _startApp,
              onLearn: _startWithTutorial,
            )
          : const HomeScreen(key: ValueKey('home')),
    );
  }
}
