/// MemoryPreferenceDelegator
///
/// - Stores data in memory while the app is running
/// - Data is cleared when the app is killed
/// - Singleton pattern (same as Android version)
///
/// Equivalent to Android MemoryPreferenceDelegator
class MemoryPreferenceDelegator {
  /// Private constructor
  MemoryPreferenceDelegator._internal();

  /// Single instance
  static final MemoryPreferenceDelegator _instance =
      MemoryPreferenceDelegator._internal();

  /// Getter for instance
  static MemoryPreferenceDelegator get instance => _instance;

  /// In-memory storage
  final Map<String, dynamic> _memoryPrefMap = {};

  /// Check key exists
  bool contains(String key) {
    return _memoryPrefMap.containsKey(key);
  }

  /// Get String value
  String getString(String key) {
    final value = _memoryPrefMap[key];
    return value is String ? value : '';
  }

  /// Get int value
  int getInt(String key) {
    final value = _memoryPrefMap[key];
    return value is int ? value : 0;
  }

  /// Get object (any type)
  T? getObject<T>(String key) {
    final value = _memoryPrefMap[key];
    return value is T ? value : null;
  }

  /// Put any value
  void put(String key, dynamic value) {
    _memoryPrefMap[key] = value;
  }

  /// Remove one key
  void remove(String key) {
    _memoryPrefMap.remove(key);
  }

  /// Clear all
  void removeAll() {
    _memoryPrefMap.clear();
  }
}
