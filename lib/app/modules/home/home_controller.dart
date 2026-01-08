import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/model/user_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../util/fullscreen_menu.dart';
import '../../controllers/user_controller.dart';
import '../../core/di/repository_locator.dart';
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
  Future<void> onReady() async {
    super.onReady();
    // configureTitleBar(TitleBarState.hidden());

    checkOwnerShop();
  }

  void removeTitle() {
    configureTitleBar(TitleBarState.hidden());
  }

  void onTapMenu() {
    openDrawer();
    // openMenu();

  }

  Future<void> checkOwnerShop() async {
    final userController = Get.find<UserController>();
    final UserModel userModel = await RepositoryLocator.userRepo.getById(userController.userInfo.uid) ?? UserModel();

    final UserModel updatedUser = userModel.copyWith(
      username: "pheng1",
    );

    RepositoryLocator.userRepo.update(userController.userInfo.uid, updatedUser);
  }

}
