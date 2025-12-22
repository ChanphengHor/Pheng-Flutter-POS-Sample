import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';

class IntroController extends BaseController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();

    Future.delayed(const Duration(seconds: 3), () {
      Get.offNamed(Routes.LOGIN);
    });
  }

  @override
  void onClose() {
    super.onClose();
  }
}
