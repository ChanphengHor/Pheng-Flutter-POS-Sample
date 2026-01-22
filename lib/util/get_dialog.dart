import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

class DialogHandling {
  DialogHandling(this._routeName);

  final String _routeName;

  void dismiss() {
    final navigator = Navigator.of(
      Get.overlayContext!,
      rootNavigator: true,
    );

    bool found = false;

    navigator.popUntil((route) {
      if (route.settings.name == _routeName) {
        found = true;
      }
      return found || route.isFirst;
    });

    if (found) {
      navigator.pop();
    }
  }
}

DialogHandling alertConfirm({
  String title = "",
  String message = "",
  String confirmText = "Confirm",
  List<Widget> Function(DialogHandling handle)? actionsBuilder,
  VoidCallback? onConfirm,
  bool absorbPointers = true,
  Color dimColor = const Color(0x73000000),
  bool dismissible = true,
}) {
  final routeName = '__alert_${DateTime.now().microsecondsSinceEpoch}';
  late DialogHandling handle;
  handle = DialogHandling(routeName);

  Get.generalDialog(
    barrierDismissible: false, // we handle dismiss ourselves (like your overlay barrier)
    barrierColor: Colors.transparent, // we draw our own dim layer
    routeSettings: RouteSettings(name: routeName),
    pageBuilder: (ctx, anim1, anim2) {
      final actions = actionsBuilder?.call(handle) ??
          <Widget>[
            TextButton(
              onPressed: () {
                handle.dismiss();
                onConfirm?.call();
              },
              child: Text(confirmText),
            ),
          ];

      return Stack(
        children: [
          // Barrier: dim + optional tap-to-dismiss
          Positioned.fill(
            child: GestureDetector(
              onTap: dismissible ? handle.dismiss : null,
              child: AbsorbPointer(
                absorbing: absorbPointers && !dismissible,
                child: ColoredBox(color: dimColor),
              ),
            ),
          ),
          // Dialog
          Center(
            child: Material(
              type: MaterialType.transparency,
              child: AlertDialog(
                title: Text(title),
                content: Text(message),
                actions: actions,
              ),
            ),
          ),
        ],
      );
    },
  );

  return handle;
}