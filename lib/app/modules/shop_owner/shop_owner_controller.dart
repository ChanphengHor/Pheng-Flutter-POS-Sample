import 'package:flutter_pos_sample/app/core/di/repository_locator.dart';
import 'package:flutter_pos_sample/app/model/shop_owner_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:flutter_pos_sample/app/modules/home/home_controller.dart';
import 'package:flutter_pos_sample/app/routes/app_pages.dart';
import 'package:get/get.dart';

import '../../core/di/controller_locator.dart';
import '../../network/firestore_service.dart';
import '../shop_list/shop_list_view.dart';
import '../status/status_screen.dart';

class ShopOwnerController extends BaseController {
  final RxList<ShopOwnerModel> ownerShopList = <ShopOwnerModel>[].obs;
  final RxInt animateIndex = (-1).obs;


  @override
  void onReady() {
    super.onReady();
    configureTitleBar(TitleBarState.hidden());
    getOwnerShopList();
  }

  Future<void> getOwnerShopList() async {
    try {
      setLoading(true);

      await RepositoryLocator.shopOwnerRepo.fetchListBy(
          ShopOwnerModel.kOwnerUids,
          ControllerLocator.userController.userInfo.uid,
          queryCondition: QueryCondition.arrayContains,
          orderBy: ShopOwnerModel.kCreatedAt,
          descending: true
      ).then((value) {
        ownerShopList.value = value ?? [];
      });

      if (!Get.isRegistered<HomeController>()) return;
      final shopOwnerModel = Get.find<HomeController>().currentOwnerShopSelected;

      if (shopOwnerModel != null) {
        ownerShopList.value = ownerShopList.map((e) => e.copyWith(
          isSelected: e.shopId == shopOwnerModel.shopId,
        )).toList();
      }
      setLoading(false);
    } catch (e) {
      print(e);
    }
  }

  Future<void> gotoShopOwnerDetail(ShopOwnerModel shopOwnerModel) async {
    final result = await Get.toNamed(
      Routes.SHOP_OWNER_DETAIL,
      arguments: shopOwnerModel,
    );

    if (result is! ShopOwnerModel) return;

    final index = ownerShopList.indexWhere((e) => e.shopId == result.shopId);

    if (index == -1) return;

    // Update the changed item
    ownerShopList[index] = result;

    animateIndex.value = index;

    // set current selected Item!
    final currentSelectedShopOwner = Get.find<HomeController>().currentOwnerShopSelected;

    // change selection by current selectedItem (Only 1 item)
    if (currentSelectedShopOwner != null) {
      ownerShopList.value = ownerShopList.map((e) => e.copyWith(
        isSelected: e.shopId == currentSelectedShopOwner.shopId,
      )).toList();
    }

    Future.delayed(const Duration(milliseconds: 600), () {
      animateIndex.value = -1; // reset
      ownerShopList.refresh();
    });
  }


  void changeSelected(ShopOwnerModel shopOwnerModel) {
    ownerShopList.value = ownerShopList.map((e) {
      final isSelected = e.shopId == shopOwnerModel.shopId;
      return e.copyWith(isSelected: isSelected);
    }).toList();
    Get.find<HomeController>().setCurrentOwnerShopSelected(shopOwnerModel);
  }

  Future<void> onCreateNewShop() async {
    final result = await ShopListView.routeTo();

    if (result != null) {
      // Navigate to Status Screen
      // await Get.toNamed(Routes.STATUS, arguments: config);
      await StatusScreen.launch(result.config);

      await getOwnerShopList();
    }
  }
}
