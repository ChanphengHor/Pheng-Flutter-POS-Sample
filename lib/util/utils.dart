import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';

class Utils {
  /// Prettifies a JSON string (adds indentation for readability).
  static String prettify(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      const encoder = JsonEncoder.withIndent('  '); // 2 spaces
      return encoder.convert(decoded);
    } catch (e) {
      return "Invalid JSON: $e";
    }
  }

  /// Returns true if internet is available
  static Future<bool> hasInternet() async {
    // First check if connected to any network
    final connectivityResults = await Connectivity().checkConnectivity();
    if (connectivityResults.contains(ConnectivityResult.none)) {
      // No network available
      return false;
    }
    return true;
  }
}