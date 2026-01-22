import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:flutter_pos_sample/app/network/firestore_service.dart';
import 'package:flutter_pos_sample/app/routes/app_pages.dart';
import 'package:flutter_pos_sample/app/theme/app_colors.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../util/fullscreen_menu.dart';
import '../../../util/utils.dart';
import '../../core/di/repository_locator.dart';
import '../../model/shop_owner_model.dart';
import '../side_menu/side_menu_controller.dart';
import '../side_menu/side_menu_view.dart';

class HomeController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void closeDrawer() => scaffoldKey.currentState?.openEndDrawer();

  final RxList<ShopOwnerModel> shopOwnerList = <ShopOwnerModel>[].obs;

  void addToCart(ShopOwnerModel product) {
    shopOwnerList.add(product);
  }

  int get itemCount => shopOwnerList.length;

  void clearCart() {
    shopOwnerList.clear();
  }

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

    final isShopExist = await checkOwnerShop();
    if (!isShopExist) {
      alertConfirm(
          title: 'No shops',
          message: 'You don’t have any shops yet. Create one now?',
          actionsBuilder: (handle) => [
            TextButton(
                child: const Text('Cancel'),
                onPressed: () {
                  handle.dismiss();
                }
            ),
            TextButton(
                child: const Text('Create'),
                onPressed: () {
                  handle.dismiss();
                  gotoShopList();
                }
            ),
          ]
      );
    }
  }

  void gotoShopList() {
    Get.toNamed(Routes.SHOP_LIST);
  }

  void removeTitle() {
    configureTitleBar(TitleBarState.hidden());
  }

  void onTapMenu() {
    openDrawer();
    // openMenu();

  }

  Future<bool> checkOwnerShop() async {
    final shopRepo = RepositoryLocator.shopOwnerRepo;
    final shopOwner = await shopRepo.findListBy("shopOwnerUIds", ControllerLocator.userController.userInfo.uid, queryCondition: QueryCondition.arrayContains);

    if (shopOwner != null) {
      DevLog.eWithTag("ShopOwner", "Has Shop");
      for (final entry in shopOwner.asMap().entries) {
        final index = entry.key;
        final element = entry.value;

        final pretty = Utils.prettify(jsonEncode(element.toJson()));
        DevLog.eWithTag("ShopOwner Item [$index]", pretty);
      }
      shopOwnerList.addAll(shopOwner);
      return true;
    } else {
      return false;
    }





    // DevLog.eWithTag("ShopOwner", "No Shop");
    // final creating = await shopRepo.createWithId("meow",
    //     ShopOwnerModel(
    //       shopId: "meow",
    //       shopName: "shopName",
    //       shopOwnerUIds: [ControllerLocator.userController.userInfo.uid],
    //     )
    // );
    //
    // if (creating) {
    //   DevLog.eWithTag("ShopOwner", "Created");
    // } else {
    //   DevLog.eWithTag("ShopOwner", "Create Failed");
    // }
    // final UserModel userModel = await RepositoryLocator.userRepo.getById(userController.userInfo.uid) ?? UserModel();
    //
    // final UserModel updatedUser = userModel.copyWith(
    //   username: "pheng1",
    // );
    //
    // RepositoryLocator.userRepo.update(userController.userInfo.uid, updatedUser);
  }

}
