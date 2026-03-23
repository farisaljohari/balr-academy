import 'dart:io';
import 'package:balr_mobile_app/features/auth/screens/splash.dart';
import 'package:balr_mobile_app/features/home/providers/level_provider.dart';
import 'package:balr_mobile_app/services/api/my_http_overrides.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:balr_mobile_app/services/locator.dart';
import 'package:balr_mobile_app/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'features/auth/screens/intro_screen.dart';
import 'features/notifications/presentation/screens/notifications_screen.dart';

// Top-level background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

// Global navigator key for navigation from anywhere in the app
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Firebase
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Apply HTTP overrides for network requests
  HttpOverrides.global = MyHttpOverrides();

  initialSetup();

  if (kDebugMode) {
    print('🚀 ========================================');
    print('🚀 BALR APP STARTED');
    print('🚀 API Base URL: ${ApiEndpoints.baseUrl}');
    print('🚀 ========================================');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => LevelProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Track app open every time the user brings the app to the foreground
      NotificationService().trackAppOpen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Your App',
      theme: ThemeData.dark(),
      home: const SplashScreen(), // Show splash screen first
      routes: {
        '/intro': (context) => const IntroScreen(),
        '/notifications': (context) => const NotificationsScreen(),
      },
    );
  }
}
