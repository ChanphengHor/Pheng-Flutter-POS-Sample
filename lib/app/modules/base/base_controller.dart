import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/controllers/theme_controller.dart';
import 'package:get/get.dart';

import '../../controllers/titlebar_controller.dart';
import '../common/title_bar_state.dart';

abstract class BaseController extends GetxController {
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

  final isLoading = false.obs;

  void showLoading() => isLoading.value = true;
  void hideLoading() => isLoading.value = false;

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