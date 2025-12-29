import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/titlebar_controller.dart';
import '../common/title_bar_state.dart';

abstract class BaseController extends GetxController {
  TitleBarState _titleBarState = const TitleBarState(
    isShowTitleBar: false
  );

  TitleBarState get titleBarState => _titleBarState;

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

  @override
  void onInit() {
    super.onInit();
  }

  static const SystemUiOverlayStyle darkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Android
    statusBarBrightness: Brightness.light,     // iOS
  );

  static const SystemUiOverlayStyle lightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Android
    statusBarBrightness: Brightness.dark,       // iOS
  );

  final isLoading = false.obs;

  void showLoading() => isLoading.value = true;
  void hideLoading() => isLoading.value = false;

  void setStatusBar(SystemUiOverlayStyle style) {
    SystemChrome.setSystemUIOverlayStyle(style);
  }

  @override
  void onReady() {
    super.onReady();
    setStatusBar(lightIcons);
    applyTitleBar();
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