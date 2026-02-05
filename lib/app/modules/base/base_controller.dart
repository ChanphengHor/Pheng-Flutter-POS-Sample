import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/controllers/theme_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/toast/toast_config.dart';
import 'package:get/get.dart';

import '../../controllers/titlebar_controller.dart';
import '../common/title_bar_state.dart';

abstract class BaseController extends GetxController {
  Color _safeAreaColor = Colors.white;

  TitleBarState _titleBarState = const TitleBarState(
    isShowTitleBar: false
  );

  SystemUiOverlayStyle _style = const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  /// Common Toast
  Timer? _toastTimer;
  Rx<ToastConfig> toastConfig = const ToastConfig().obs;

  void setStatusBarTheme(SystemUiOverlayStyle style) {
    _style = style;
    applyStatusBarTheme();
  }

  void showToast(ToastConfig toastConfig, {Duration duration = const Duration(seconds: 3)}) {
    _toastTimer?.cancel();
    this.toastConfig.value = toastConfig;
    _toastTimer = Timer(duration, () {
      this.toastConfig.value = const ToastConfig(isShow: false);
    });
  }

  void setSafeAreaColor(Color color) {
    if (!Get.isRegistered<ThemeController>()) return;
    _safeAreaColor = color;
    Get.find<ThemeController>().setSafeAreaColor(_safeAreaColor);
  }

  void applySafeAreaColor() {
    if (!Get.isRegistered<ThemeController>()) return;
    Get.find<ThemeController>().setSafeAreaColor(_safeAreaColor);
  }

  void applyStatusBarTheme() {
    if (!Get.isRegistered<ThemeController>()) return;
    Get.find<ThemeController>().setStatusBar(_style);
  }


  /// Set / update title bar state
  void configureTitleBar(TitleBarState state) {
    _titleBarState = state;
    applyTitleBar();
  }

  /// Push this screen's state to the global TitleBarController
  void applyTitleBar() {
    if (!Get.isRegistered<TitleBarController>()) return;
    Get.find<TitleBarController>().configure(_titleBarState);
  }

  final isShowLoadingDialog = false.obs;
  final isLoading = false.obs;

  void showLoadingDialog() => isShowLoadingDialog.value = true;
  void hideLoadingDialog() => isShowLoadingDialog.value = false;

  void setLoading(bool value) => isLoading.value = value;

  @override
  void onReady() {
    super.onReady();
    applyTitleBar();
    applyStatusBarTheme();
  }

  void showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

}