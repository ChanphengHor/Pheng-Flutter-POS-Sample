import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get.dart';

class HomeController extends BaseController {

  var uuid = ''.obs;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args != null) {
      final inputMap = Map<String, String>.from(args['inputMap']);
      uuid.value = inputMap['uuid']?.toString() ?? '';
    }
  }
}
