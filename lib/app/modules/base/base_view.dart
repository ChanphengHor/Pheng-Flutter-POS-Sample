import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/route_resume.dart';
import 'package:flutter_pos_sample/app/modules/common/common_view.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import 'base_controller.dart';

abstract class BaseView<T extends BaseController> extends GetView<T> {
  const BaseView({super.key});

  Widget buildPage(BuildContext context);

  /// override in screens that want "onResume"
  void onResume() {
    controller.applyTitleBar();
    controller.applyStatusBarTheme();
    controller.applySafeAreaColor();
  }

  @override
  Widget build(BuildContext context) {
    return RouteResume(
      onResume: onResume,
      child: Obx(() => CommonView(
        loading: controller.isShowLoadingDialog.value,
        toastConfig: controller.toastConfig.value,
        child: buildPage(context),
      )),
    );
  }
}