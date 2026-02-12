import 'dart:convert';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class Utils {
  static final RegExp _ansiRegex = RegExp(r'\x1B\[[0-9;]*m');

  /// Prettifies a JSON string (adds indentation for readability).
  static String prettify(Object? value, {int indent = 2}) {
    try {
      final encoder = JsonEncoder.withIndent(
        ' ' * indent,
        _toEncodable,
      );

      final pretty = encoder.convert(value);
      return pretty.replaceAll(_ansiRegex, '');
    } catch (e) {
      return '<< Invalid JSON: $e >>';
    }
  }

  static Object? _toEncodable(dynamic v) {
    if (v == null) return null;

    // Firestore
    if (v is Timestamp) {
      return v.toDate().toIso8601String();
    }

    // Dart core
    if (v is DateTime) {
      return v.toIso8601String();
    }

    // Fallback (enums, objects, etc.)
    return v.toString();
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

extension HexColor on String {
  Color toColor() {
    String hexString = this.replaceAll("#", "");
    if (hexString.length == 6) {
      hexString = "FF$hexString"; // Add full opacity (FF)
    }
    // Parse the hex string as a radix 16 (hexadecimal) integer
    // If invalid, a default color can be returned (e.g., Colors.black)
    return Color(int.parse(hexString, radix: 16));
  }
}