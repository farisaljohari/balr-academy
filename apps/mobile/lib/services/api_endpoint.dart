import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class ApiEndpoints {
  // Load API base URL from environment variables
  // Fallback to production URL if not set
  static String baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/';

  /// Log API configuration (debug only)
  static void logConfig() {
    debugPrint('API Base URL: $baseUrl');
  }

  static const String signUp = 'authentication/user/signup';
  static const String login = 'authentication/user/login';
  static const String logout = 'authentication/user/logout';
  static const String forgetPassword = 'authentication/user/forget-password';
  static const String sendOtp = 'authentication/user/send-otp';
  static const String verifyOtp = 'authentication/user/verify-otp';
  static const String getUser = 'user/{userUuid}';

  // Drills endpoints
  static const String getDrillCategories = 'drills/categories';
  static String getDrillsByCategory(String categoryId) =>
      'drills/categories/$categoryId/drills';

  // User Progress endpoints
  static const String getUserProgress = 'user-progress/';
  static const String completeDrillSession = 'user-progress/complete-session';
  static String getDrillHistory(int limit) => 'user-progress/history/$limit';

  // Session Plans endpoints
  static const String getSessionPlans = 'session-plans';
  static String getSessionPlan(String sessionId) => 'session-plans/$sessionId';
  static String updateSessionProgress(String sessionId) => 'session-plans/$sessionId/progress';

  // Training Plans endpoints
  static const String createTrainingPlan = 'training-plans';
  static const String getActivePlan = 'training-plans/active';
  static String getTrainingPlan(String planId) => 'training-plans/$planId';
  static String getCalendarMonth(String planId, String month) => 'training-plans/$planId/calendar?month=$month';
  static String markDayComplete(String planId, String dayId) => 'training-plans/$planId/days/$dayId/complete';
  static String swapDaySession(String planId, String dayId) => 'training-plans/$planId/days/$dayId/session';
  static String deleteTrainingPlan(String planId) => 'training-plans/$planId';
  static const String addPlanEvent = 'training-plans/events';
  static String deletePlanEvent(String eventId) => 'training-plans/events/$eventId';
  static String updatePlanDayDrillProgress(String planId, String dayId) => 'training-plans/$planId/days/$dayId/drill-progress';
  static const String getLastCompletedPlan = 'training-plans/last-completed';
  static String getPlanSummary(String planId) => 'training-plans/$planId/summary';
  static String finalizePlan(String planId) => 'training-plans/$planId/finalize';
  static String cancelTrainingPlan(String planId) => 'training-plans/$planId/cancel';
  static String dismissTrainingPlan(String planId) => 'training-plans/$planId/dismiss';
  static String editTrainingPlan(String planId) => 'training-plans/$planId/edit';

  // Notifications endpoints
  static const String registerDeviceToken = 'notifications/device-token';
  static const String unregisterDeviceToken = 'notifications/device-token';
  static const String getNotifications = 'notifications';
  static const String getUnreadCount = 'notifications/unread-count';
  static String markNotificationRead(String id) => 'notifications/$id/read';
  static const String markAllNotificationsRead = 'notifications/read-all';

  // Profile endpoints
  static const String getProfile = 'user/profile';
  static const String updateProfile = 'user/profile';
  static const String uploadProfilePicture = 'user/profile/picture';
  static const String removeProfilePicture = 'user/profile/picture';
  static const String changePassword = 'user/profile/change-password';
  static const String changePasswordSendOtp = 'user/profile/change-password/send-otp';
  static const String getNotificationPreferences = 'user/profile/notification-preferences';
  static const String updateNotificationPreferences = 'user/profile/notification-preferences';
  static const String deleteAccount = 'user/profile/delete-account';
  static const String deleteAccountSendOtp = 'user/profile/delete-account/send-otp';
  static const String reactivateAccount = 'user/profile/reactivate';
  static const String resetPassword = 'authentication/user/reset-password';

  // App Rating endpoints
  static const String submitRating = 'app/rate';
  static const String getUserRating = 'app/rate';
}
