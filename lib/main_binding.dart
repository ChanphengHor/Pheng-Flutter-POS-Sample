import 'package:flutter_pos_sample/app/controllers/setting_controller.dart';
import 'package:flutter_pos_sample/app/controllers/theme_controller.dart';
import 'package:flutter_pos_sample/app/controllers/titlebar_controller.dart';
import 'package:flutter_pos_sample/app/repo/shop_owner_repo.dart';
import 'package:flutter_pos_sample/app/repo/shop_repo.dart';
import 'package:get/get.dart';

import 'app/controllers/auth_controller.dart';
import 'app/controllers/user_controller.dart';
import 'app/repo/user_repo.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    // Register all controllers at once
    Get.put(AuthController(), permanent: true);
    Get.put<UserController>(UserController(), permanent: true);
    Get.put<SettingController>(SettingController(), permanent: true);
    Get.put<TitleBarController>(TitleBarController(), permanent: true);
    Get.put<ThemeController>(ThemeController(), permanent: true);

    // Repositories
    Get.lazyPut<UserRepo>(() => UserRepo(), fenix: true);
    Get.lazyPut<ShopOwnerRepo>(() => ShopOwnerRepo(), fenix: true);
    Get.lazyPut<ShopRepo>(() => ShopRepo(), fenix: true);

  }

}