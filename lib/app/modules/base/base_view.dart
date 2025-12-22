import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/common/common_view.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import 'base_controller.dart';

abstract class BaseView<T extends BaseController> extends GetView<T> {
  const BaseView({super.key});

  Widget buildPage(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return Obx(() => CommonView(
      loading: controller.isLoading.value,
      child: buildPage(context),
    ));
  }
}