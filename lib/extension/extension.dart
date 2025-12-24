extension SafeString on Object? {
  String toSafeString([String defaultValue = '']) {
    return this?.toString() ?? defaultValue;
  }
}