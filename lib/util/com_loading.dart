import 'package:flutter/material.dart';

import 'dialog_handling.dart';

class CommLoading {
  final BuildContext context;
  final bool _absorbPointer = true;
  final Color _dimColor = const Color(0x73000000);

  DialogHandling? _dialogHandling;

  CommLoading(this.context);

  void show() {
    if (_dialogHandling != null) return; // ✅ prevent stacking

    final overlay = Overlay.of(context, rootOverlay: true);
    final entry = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: _absorbPointer,
              child: ColoredBox(color: _dimColor),
            ),
          ),
          const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ],
      ),
    );

    overlay.insert(entry);
    _dialogHandling = DialogHandling(entry);
  }

  void dismiss() {
    _dialogHandling?.dismiss();
    _dialogHandling = null; // ✅ allow re-show later
  }
}
