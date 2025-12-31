import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ThemeController extends GetxController {
  final systemUiStyle = statusBarLightIcons.obs;

  void setDarkStatusBar() => setStatusBar(statusBarDarkIcons);
  void setLightStatusBar() => setStatusBar(statusBarLightIcons);

  void setStatusBar(SystemUiOverlayStyle style) {
    systemUiStyle.value = style;
    SystemChrome.setSystemUIOverlayStyle(style);
  }

  static const statusBarDarkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  static const statusBarLightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

}