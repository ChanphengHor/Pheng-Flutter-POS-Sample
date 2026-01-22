import 'package:flutter_pos_sample/app/repo/shop_owner_repo.dart';
import 'package:flutter_pos_sample/app/repo/shop_repo.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';

import '../../repo/user_repo.dart';

class RepositoryLocator {
  static UserRepo get userRepo => Get.find<UserRepo>();
  static ShopOwnerRepo get shopOwnerRepo => Get.find<ShopOwnerRepo>();
  static ShopRepo get shopRepo => Get.find<ShopRepo>();
}