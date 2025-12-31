import 'package:get/get.dart';

import 'user_verify_controller.dart';

class UserVerifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserVerifyController>(
      () => UserVerifyController(),
    );
  }
}
