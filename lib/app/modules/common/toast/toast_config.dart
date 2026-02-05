import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';


class ToastConfig {
  final bool isShow;
  final String message;
  final Color messageColor;
  final bool isError;
  final Color layoutBgColor;
  final bool dismissable;

  const ToastConfig({
    this.isShow = false,
    this.message = '',
    this.isError = false,
    this.layoutBgColor = AppColors.primaryDark,
    this.messageColor = Colors.white,
    this.dismissable = false
  });

  const ToastConfig.show(this.message)
      : isShow = true,
        messageColor = Colors.white,
        isError = false,
        layoutBgColor = AppColors.primaryDark,
        dismissable = false;

  const ToastConfig.showError(this.message)
      : isShow = true,
        messageColor = Colors.white,
        isError = true,
        layoutBgColor = AppColors.primaryDark,
        dismissable = false;
}
