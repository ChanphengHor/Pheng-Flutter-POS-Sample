import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/controllers/theme_controller.dart';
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

  void setStatusBarTheme(SystemUiOverlayStyle style) {
    _style = style;
    applyStatusBarTheme();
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

}