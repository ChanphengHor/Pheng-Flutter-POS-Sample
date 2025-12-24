import 'package:flutter_pos_sample/app/controllers/setting_controller.dart';
import 'package:get/get.dart';

import 'app/controllers/user_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    // Register all controllers at once
    Get.put<UserController>(UserController(), permanent: true);
    Get.put<SettingController>(SettingController(), permanent: true);
  }

}