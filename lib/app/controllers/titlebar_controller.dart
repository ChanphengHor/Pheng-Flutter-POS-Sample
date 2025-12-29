import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get.dart';

class TitleBarController extends GetxController {
  final isShowTitleBar = false.obs;
  final title = 'My App'.obs;
  final showBackButton = false.obs;
  final showXButton = false.obs;
  final actions = Rx<List<Widget>?>(null);
  final centerTitle = true.obs;
  Rx<VoidCallback?> onBackPressed = Rx<VoidCallback?>(null);

  void hide() => isShowTitleBar.value = false;
  void show() => isShowTitleBar.value = true;

  void configure(TitleBarState state) {
    title.value = state.title;
    showBackButton.value = state.showBackButton;
    showXButton.value = state.showXButton;
    actions.value = state.actions;
    centerTitle.value = state.centerTitle;
    onBackPressed.value = state.onBackPressed;
    isShowTitleBar.value = state.isShowTitleBar;
  }
}