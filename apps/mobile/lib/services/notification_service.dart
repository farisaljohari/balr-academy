import 'dart:io';
import 'package:balr_mobile_app/main.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  bool _initialized = false;
  DateTime? _lastTokenRegistration;

  Future<void> initialize() async {
    if (_initialized) return;

    // Request permissions (iOS)
    await _requestPermissions();

    // Initialize local notifications for foreground display
    await _initLocalNotifications();

    // On iOS, wait for APNs token before requesting FCM token
    if (Platform.isIOS) {
      String? apnsToken = await _messaging.getAPNSToken();
      if (apnsToken == null) {
        // APNs token not ready yet, wait and retry
        await Future.delayed(const Duration(seconds: 3));
        apnsToken = await _messaging.getAPNSToken();
      }
      if (kDebugMode) {
        print('🔔 APNs Token available: ${apnsToken != null}');
      }
    }

    // Get FCM token
    try {
      _fcmToken = await _messaging.getToken();
      if (kDebugMode) {
        print('🔔 FCM Token obtained');
      }
      // Register token with backend on first initialization
      if (_fcmToken != null) {
        registerTokenWithBackend();
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ FCM token not available yet: $e');
      }
    }

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      if (kDebugMode) {
        print('🔔 FCM Token refreshed');
      }
      registerTokenWithBackend();
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check for initial message (app opened from terminated state via notification)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (kDebugMode) {
      print('🔔 Notification permission: ${settings.authorizationStatus}');
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: [
        DarwinNotificationCategory(
          'balr_notification',
        ),
      ],
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        // Navigate to notifications screen on tap
        _navigateToNotifications();
      },
    );

    // Create Android notification channel
    const androidChannel = AndroidNotificationChannel(
      'balr_notifications',
      'BALR Notifications',
      description: 'Training reminders and event notifications',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  /// Downloads an image from a URL and returns it as bytes, or null on failure.
  Future<Uint8List?> _downloadImage(String url) async {
    try {
      final dio = Dio();
      final response = await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.data != null) {
        return Uint8List.fromList(response.data!);
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Failed to download notification image: $e');
      }
    }
    return null;
  }

  /// Loads the BALR logo from bundled assets as bytes.
  Future<Uint8List?> _loadBundledLogo() async {
    try {
      final byteData = await rootBundle.load('assets/images/logo-no-bg.png');
      return byteData.buffer.asUint8List();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Failed to load bundled logo: $e');
      }
    }
    return null;
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    if (kDebugMode) {
      print('🔔 Foreground message: ${message.notification?.title}');
    }

    final notification = message.notification;
    if (notification == null) return;

    // Try to get the image URL from the notification or data payload
    final imageUrl = message.data['imageUrl'] ??
        message.notification?.android?.imageUrl ??
        message.notification?.apple?.imageUrl;

    // Load image: try remote URL first, then fall back to bundled asset
    Uint8List? imageBytes;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      imageBytes = await _downloadImage(imageUrl);
    }
    imageBytes ??= await _loadBundledLogo();

    // Build Android notification details with BALR branding
    AndroidNotificationDetails androidDetails;
    if (imageBytes != null) {
      final largeIcon = ByteArrayAndroidBitmap(imageBytes);
      androidDetails = AndroidNotificationDetails(
        'balr_notifications',
        'BALR Notifications',
        channelDescription: 'Training reminders and event notifications',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        largeIcon: largeIcon,
        color: const Color(0xFF000000),
        colorized: true,
        styleInformation: BigTextStyleInformation(
          notification.body ?? '',
          contentTitle: notification.title,
          summaryText: 'BALR Soccer Training',
        ),
      );
    } else {
      androidDetails = const AndroidNotificationDetails(
        'balr_notifications',
        'BALR Notifications',
        channelDescription: 'Training reminders and event notifications',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
    }

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    if (kDebugMode) {
      print('🔔 Notification tapped');
    }
    _navigateToNotifications();
  }

  void _navigateToNotifications() {
    // Use the global navigator key to navigate
    navigatorKey.currentState?.pushNamed('/notifications');
  }

  // Register FCM token with the backend
  Future<void> registerTokenWithBackend() async {
    if (_fcmToken == null) return;

    try {
      final httpService = HTTPService();
      await httpService.post(
        path: ApiEndpoints.registerDeviceToken,
        body: {
          'token': _fcmToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
        expectedResponseModel: (data) => data,
      );
      if (kDebugMode) {
        print('🔔 FCM token registered with backend');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to register FCM token: $e');
      }
    }
  }

  /// Call on every app resume to track user activity.
  /// Re-registers the device token which updates device_token.updatedAt on the backend.
  /// Throttled to max once per hour to avoid unnecessary API calls.
  Future<void> trackAppOpen() async {
    if (_fcmToken == null) return;

    final now = DateTime.now();
    if (_lastTokenRegistration != null &&
        now.difference(_lastTokenRegistration!).inMinutes < 60) {
      return; // Already registered within the last hour
    }

    _lastTokenRegistration = now;
    registerTokenWithBackend();
  }

  // Reset state (call on logout so re-login re-initializes)
  void reset() {
    _initialized = false;
    _fcmToken = null;
  }

  // Unregister FCM token (call on logout)
  Future<void> unregisterTokenFromBackend() async {
    if (_fcmToken == null) return;

    try {
      final httpService = HTTPService();
      await httpService.delete(
        path: ApiEndpoints.unregisterDeviceToken,
        expectedResponseModel: (data) => data,
      );
      if (kDebugMode) {
        print('🔔 FCM token unregistered from backend');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to unregister FCM token: $e');
      }
    }
  }
}
