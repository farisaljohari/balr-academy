import 'package:dio/dio.dart';

/// Extracts a user-friendly error message from any exception type.
///
/// Handles DioException (with server response parsing), custom app exceptions,
/// and generic exceptions. Always returns a readable string.
String extractErrorMessage(Object error) {
  // DioException — extract server message from response body
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
      if (msg is List && msg.isNotEmpty) return msg.join('. ');
    }

    // Fallback based on DioException type
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check and try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  // For any exception with a `message` field (AuthRemoteException, APIException, etc.)
  final errorStr = error.toString();

  // Strip common exception prefixes
  final prefixes = [
    RegExp(r'^AuthRemoteException\(\d+\):\s*'),
    RegExp(r'^Exception:\s*'),
    RegExp(r'^APIException:\s*'),
    RegExp(r'^ServerFailure:\s*'),
  ];
  String cleaned = errorStr;
  for (final prefix in prefixes) {
    cleaned = cleaned.replaceFirst(prefix, '');
  }

  if (cleaned.isNotEmpty) return cleaned;

  return 'Something went wrong. Please try again.';
}
