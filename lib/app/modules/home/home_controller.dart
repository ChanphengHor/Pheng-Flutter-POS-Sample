import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:flutter_pos_sample/app/modules/shop_list/shop_list_view.dart';
import 'package:flutter_pos_sample/app/modules/status/status_screen.dart';
import 'package:flutter_pos_sample/app/modules/status/status_view_config.dart';
import 'package:flutter_pos_sample/app/network/firestore_service.dart';
import 'package:flutter_pos_sample/app/routes/app_pages.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:flutter_pos_sample/util/shared_pref.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_ticket_provider_mixin.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../util/fullscreen_menu.dart';
import '../../../util/utils.dart';
import '../../core/di/repository_locator.dart';
import '../../model/shop_owner_model.dart';
import '../side_menu/side_menu_controller.dart';
import '../side_menu/side_menu_view.dart';

class HomeController extends BaseController with GetSingleTickerProviderStateMixin {

  /// place holder animation controller
  late AnimationController animLoadingController;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void closeDrawer() => scaffoldKey.currentState?.openEndDrawer();

  /// ShopOwner List
  final RxList<ShopOwnerModel> shopOwnerList = <ShopOwnerModel>[].obs;
  int get itemCount => shopOwnerList.length;
  final isShowingTextNotFound = false.obs;
  late final owerListFetched = false.obs;
  final _currentOwnerShopSelected = Rxn<ShopOwnerModel>();

  void addToCart(ShopOwnerModel product) {
    shopOwnerList.add(product);
  }

  void setCurrentOwnerShopSelected(ShopOwnerModel shopOwnerModel) {
    _currentOwnerShopSelected.value = shopOwnerModel;
    SharedPref.setString(ShopOwnerModel.kSelectedShopId, shopOwnerModel.shopId);
  }

  ShopOwnerModel? get currentOwnerShopSelected => _currentOwnerShopSelected.value;


  @override
  void onInit() {
    super.onInit();


    animLoadingController = AnimationController(
      vsync: this,
      lowerBound: 0.0,
      upperBound: 1,
    );
  }

  void playAnimNotFound() {
    animLoadingController
        .forward(from: 0.0)
        .whenComplete(() {
          if (owerListFetched.value) {
            isShowingTextNotFound.value = shopOwnerList.isEmpty;
            return;
          }
          playAnimNotFound();
        }
    );
  }

  // void playAnimLoading() {
  //   animLoadingController
  //       .forward(from: 0.0)
  //       .whenComplete(() => playAnimLoading());
  // }

  void clearCart() {
    shopOwnerList.clear();
  }

  @override
  void onClose() {
    animLoadingController.dispose();
    super.onClose();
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
    // if (!isShopExist) {
    //   alertConfirm(
    //       title: 'No shops',
    //       message: 'You don’t have any shops yet. Create one now?',
    //       actionsBuilder: (handle) => [
    //         TextButton(
    //             child: const Text('Cancel'),
    //             onPressed: () {
    //               handle.dismiss();
    //             }
    //         ),
    //         TextButton(
    //             child: const Text('Create'),
    //             onPressed: () {
    //               handle.dismiss();
    //               gotoShopList();
    //             }
    //         ),
    //       ]
    //   );
    // }
  }

  Future<void> gotoShopList() async {
    final result = await ShopListView.routeTo();

    // ✅ Check if shop was created successfully
    if (result != null) {
      // Navigate to Status Screen
      // await Get.toNamed(Routes.STATUS, arguments: config);
      await StatusScreen.launch(result.config);

      playAnimNotFound();

      await checkOwnerShop();
    }
  }

  void removeTitle() {
    configureTitleBar(TitleBarState.hidden());
  }

  void onTapMenu() {
    openDrawer();
    // openMenu();

  }

  Future<bool> checkOwnerShop() async {
    isShowingTextNotFound.value = false;
    owerListFetched.value = false;
    final shopRepo = RepositoryLocator.shopOwnerRepo;
    final shopOwner = await shopRepo.fetchListBy(
        ShopOwnerModel.kOwnerUids,
        ControllerLocator.userController.userInfo.uid,
        queryCondition: QueryCondition.arrayContains,
        orderBy: ShopOwnerModel.kCreatedAt,
        descending: true
    );
    var result = false;
    if (shopOwner != null) {
      DevLog.eWithTag("ShopOwner", "Has Shop");
      for (final entry in shopOwner.asMap().entries) {
        final index = entry.key;
        final element = entry.value;

        final pretty = Utils.prettify(element.toJson());
        DevLog.eWithTag("ShopOwner Item [$index]", pretty);
      }

      await Future.delayed(const Duration(seconds: 1));
      shopOwnerList.addAll(shopOwner);
      if (await SharedPref.containsKey(ShopOwnerModel.kSelectedShopId)) {
        final selectedShopId = await SharedPref.getString(ShopOwnerModel.kSelectedShopId);
        final shopOwnerModel = shopOwnerList.firstWhere((element) => element.shopId == selectedShopId);
        setCurrentOwnerShopSelected(shopOwnerModel);
      } else {
        setCurrentOwnerShopSelected(shopOwnerList.first);
      }
      result = true;
    } else {
      result = false;
    }

    owerListFetched.value = true;
    return result;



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
