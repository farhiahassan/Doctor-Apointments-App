import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConstants {
  static String get baseUrl {
    // Web
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    try {
      // Android Emulator
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:5000';
      }

      // Desktop (Windows / macOS / Linux)
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        return 'http://localhost:5000';
      }
    } catch (e) {
      // ignore
    }

    // Fallback
    return 'http://localhost:5000';
  }
}
