import 'package:get/get.dart';

import 'shop_owner_detail_controller.dart';

class ShopOwnerDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopOwnerDetailController>(
      () => ShopOwnerDetailController(),
    );
  }
}
