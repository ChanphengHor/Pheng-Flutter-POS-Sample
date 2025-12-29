import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent, // Android
          statusBarIconBrightness: Brightness.light, // Android -> white icons
          statusBarBrightness: Brightness.dark, // iOS -> white icons
        ),
        child : Obx(() => CommonView(
          loading: controller.isLoading.value,
          child: RouteResume(
              onResume: onResume,
              child: buildPage(context)
          ),
        ))
    );
  }
}