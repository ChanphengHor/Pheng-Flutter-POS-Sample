import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../util/fullscreen_menu.dart';
import '../common/title_bar.dart';
import '../side_menu/side_menu_controller.dart';
import '../side_menu/side_menu_view.dart';

class HomeController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void closeDrawer() => scaffoldKey.currentState?.openEndDrawer();

  void openMenu() {
    FullscreenMenu.open(
      child: GetBuilder<SideMenuController>(
        init: SideMenuController(),
        builder: (_) => const SideMenuView(),
      ),
    );
  }
  void closeMenu() => FullscreenMenu.close();

  @override
  void onReady() {
    super.onReady();
    // configureTitleBar(TitleBarState.hidden());
  }

  void removeTitle() {
    configureTitleBar(TitleBarState.hidden());
  }

  void onTapMenu() {
    openDrawer();
    // openMenu();

  }

}
