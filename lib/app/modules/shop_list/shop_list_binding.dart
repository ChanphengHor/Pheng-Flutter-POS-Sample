import 'package:flutter_pos_sample/app/modules/status/status_controller.dart';
import 'package:get/get.dart';

import 'shop_list_controller.dart';

class ShopListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopListController>(
      () => ShopListController(),
    );
  }
}
