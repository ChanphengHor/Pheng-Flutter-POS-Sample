import 'package:flutter_pos_sample/app/controllers/auth_controller.dart';
import 'package:flutter_pos_sample/app/controllers/user_controller.dart';
import 'package:flutter_pos_sample/app/modules/home/home_controller.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';

class ControllerLocator {
  static AuthController get authController => Get.find<AuthController>();
  static UserController get userController => Get.find<UserController>();
  static HomeController get homeController => Get.find<HomeController>();
}