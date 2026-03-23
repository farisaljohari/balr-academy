import 'dart:io';
import 'package:flutter/foundation.dart';

/// HTTP overrides that bypass SSL certificate validation ONLY in debug mode.
/// In release builds, the default certificate validation is used.
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    if (kDebugMode) {
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
    }
    return client;
  }
}
