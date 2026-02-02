import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/status/status_view_config.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:get/get.dart';

class StatusController extends BaseController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;

  final Rx<StatusViewConfig> config = const StatusViewConfig(
    message: '',
    isError: true,
  ).obs;

  /// Call this from PageView usage
  void setConfig(StatusViewConfig c) => config.value = c;

  @override
  void onInit() {
    super.onInit();

    animationController = AnimationController(
      vsync: this,
      lowerBound: 0.0,
      upperBound: 0.60,
    );

    DevLog.eWithTag("STATUS", "STATUS");

    // If launched via routing with arguments, pick them up
    final args = Get.arguments;
    if (args is StatusViewConfig) {
      config.value = args;
    }
  }

  void play() {
    animationController.forward(from: 0.0);
  }


  @override
  void onReady() {
    super.onReady();
    DevLog.eWithTag("ONREADY", "ONREADY1");
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

}
