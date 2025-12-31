import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get.dart';

import '../modules/common/title_bar.dart';

class TitleBarController extends GetxController {
  final isShowTitleBar = false.obs;
  final title = 'My App'.obs;
  final showBackButton = false.obs;
  final showXButton = false.obs;
  final centerTitle = true.obs;
  final onBackPressed = Rxn<VoidCallback?>(null);
  final titleOptions = Rxn<TitleOptions?>(null);

  void hide() => isShowTitleBar.value = false;
  void show() => isShowTitleBar.value = true;

  void configure(TitleBarState state) {
    title.value = state.title;
    showBackButton.value = state.showBackButton;
    showXButton.value = state.showXButton;
    centerTitle.value = state.centerTitle;
    onBackPressed.value = state.onBackPressed;
    isShowTitleBar.value = state.isShowTitleBar;
    titleOptions.value = state.titleOptions;
  }
}