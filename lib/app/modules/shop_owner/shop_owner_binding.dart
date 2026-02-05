import 'package:get/get.dart';

import 'shop_owner_controller.dart';

class ShopOwnerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopOwnerController>(
      () => ShopOwnerController(),
    );
  }
}
