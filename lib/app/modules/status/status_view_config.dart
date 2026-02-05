import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class StatusViewConfig {
  final String message;
  final Color messageColor;
  final bool isError;
  final Color layoutBgColor;
  final bool dismissable;

  /// If null => no button shown.
  final StatusViewButton? button;

  const StatusViewConfig({
    this.message = '',
    this.isError = false,
    this.layoutBgColor = AppColors.primary,
    this.messageColor = Colors.white,
    this.dismissable = false,
    this.button,
  });

  StatusViewConfig copyWith({
    String? message,
    Color? messageColor,
    bool? isError,
    Color? layoutBgColor,
    bool? dismissable,
    StatusViewButton? button,
  }) {
    return StatusViewConfig(
      message: message ?? this.message,
      messageColor: messageColor ?? this.messageColor,
      isError: isError ?? this.isError,
      layoutBgColor: layoutBgColor ?? this.layoutBgColor,
      dismissable: dismissable ?? this.dismissable,
      button: button ?? this.button,
    );
  }
}


class StatusViewButton {
  final String text;
  final Color buttonColor;
  final Color textColor;
  final VoidCallback? onPressed;

  const StatusViewButton({
    required this.text,
    this.buttonColor = const Color(0xFF5AAEF1), // blue
    this.textColor = const Color(0xFFFFFFFF),   // white
    this.onPressed,
  });

  StatusViewButton copyWith({
    String? text,
    Color? buttonColor,
    Color? textColor,
    VoidCallback? onPressed,
  }) {
    return StatusViewButton(
      text: text ?? this.text,
      buttonColor: buttonColor ?? this.buttonColor,
      textColor: textColor ?? this.textColor,
      onPressed: onPressed ?? this.onPressed,
    );
  }
}
