import 'package:flutter/material.dart';

/// Save Modal Entry
class DialogHandling {

  DialogHandling(this._entry);
  OverlayEntry? _entry; // not late/final; we null it out on dismiss

  bool get mounted => _entry != null;

  void dismiss() {
    final e = _entry;
    if (e == null) return; // already dismissed
    e.remove();
    _entry = null;
  }
}