import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/model/shop_owner_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

import '../../core/di/repository_locator.dart';
import '../../model/shop_model.dart';
import '../../theme/app_colors.dart';
import '../status/status_view_config.dart';

enum ShopStep { selectShop, inputShopName}

class _TitleBarConfig {
  final bool prevEnabled;
  final bool prevBtnHide;
  final bool nextEnabled;
  final bool nextBtnHide;
  final String nextBtnText;
  final String descriptionText;

  const _TitleBarConfig({
    required this.prevEnabled,
    required this.prevBtnHide,
    required this.nextEnabled,
    required this.nextBtnHide,
    required this.nextBtnText,
    required this.descriptionText,
  });

  _TitleBarConfig copyWith({
    bool? prevEnabled,
    bool? prevBtnHide,
    bool? nextEnabled,
    bool? nextBtnHide,
    String? nextBtnText,
    String? descriptionText,
  }) {
    return _TitleBarConfig(
      prevEnabled: prevEnabled ?? this.prevEnabled,
      prevBtnHide: prevBtnHide ?? this.prevBtnHide,
      nextEnabled: nextEnabled ?? this.nextEnabled,
      nextBtnHide: nextBtnHide ?? this.nextBtnHide,
      nextBtnText: nextBtnText ?? this.nextBtnText,
      descriptionText: descriptionText ?? this.descriptionText,
    );
  }
}



class ShopListController extends BaseController {
  /// Shop List
  final startAnimateShimmer = false.obs;
  final shopList = <ShopModel>[].obs;
  final selectedShop = Rxn<ShopModel>();
  final selectIndex = (-1).obs;

  /// Pager Step
  final selectedStep = ShopStep.selectShop.obs;
  final steps = <ShopStep>[ShopStep.selectShop, ShopStep.inputShopName].obs;
  int get currentIndex => selectedStep.value.index;
  int get pageCount => steps.length;
  /// PageController for PageView
  final pageController = PageController();

  /// Layout
  var headerHeight = 100.0.obs;
  final titleBarConfig = Rx<_TitleBarConfig>(_TitleBarConfig(
    prevEnabled: false,
    prevBtnHide: true,
    nextEnabled: false,
    nextBtnHide: false,
    nextBtnText: 'Next',
    descriptionText: 'Choose your business type:',
  ));

  final statusConfig = Rx<StatusViewConfig>(
    StatusViewConfig(
      message: '',
      isError: false,
      layoutBgColor: AppColors.primary,
      messageColor: Colors.white,
    )
  );

  /// Input Shop Name
  final shopNameController = TextEditingController();
  final focusShopName = FocusNode();
  final shopName = ''.obs;

  @override
  void onInit() {
    super.onInit();

    // Listen to TextField changes
    shopNameController.addListener(() {
      final text = shopNameController.text;
      if (text.isEmpty) {
        shopName.value = selectedShop.value?.shopName??'';
      } else {
        shopName.value = shopNameController.text;
      }
    });
  }

  void onShopItemClicked(int index) {
    final prevIndex = selectIndex.value;
    if (prevIndex != index) {
      selectIndex.value = index;
      selectedShop.value = shopList[index];
      shopName.value = selectedShop.value?.shopName??'';
      shopNameController.text = shopName.value;
    } else {
      selectIndex.value = -1;
      selectedShop.value = null;
    }
    titleBarConfig.value = titleBarConfig.value.copyWith(
      nextEnabled: selectedShop.value != null
    );
  }


  Future<void> onGoNext() async {
    ShopStep currentShopStep = stepByIndex(currentIndex);

    /// Go Next on Current Step
    switch (currentShopStep) {
      case ShopStep.selectShop:
        titleBarConfig.value = titleBarConfig.value.copyWith(
            prevBtnHide: true
        );
        break;
      case ShopStep.inputShopName:
        focusShopName.unfocus();
        await Future.delayed(const Duration(milliseconds: 200));
        await createShopOwner();
        break;
    }

    final next = currentIndex + 1;
    if (next >= pageCount) return;

    ShopStep nextStep = stepByIndex(next);
    switch (nextStep) {
      case ShopStep.selectShop:
        break;
      case ShopStep.inputShopName:
        focusShopName.unfocus();
        break;
    }

    //Go Next
    goNext();
  }

  void goNext() {
    final next = currentIndex + 1;
    if (next >= pageCount) return;
    pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    ).then((_) {
      // ✅ After animation completes, check and focus
      final isInputStep = isCurrentStep(ShopStep.inputShopName);
      if (isInputStep) {
        Future.delayed(Duration(milliseconds: 100), () {
          focusShopName.requestFocus();
          shopNameController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: shopNameController.text.length,
          );
        });
      }
    });
  }

  void goPrev() {
    final prev = currentIndex - 1;
    if (prev < 0) return;

    pageController.animateToPage(
      prev,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    ).then((_) {
      // ✅ After animation completes, check and focus
      final isInputStep = isCurrentStep(ShopStep.inputShopName);
      if (isInputStep) {
        Future.delayed(Duration(milliseconds: 100), () {
          focusShopName.requestFocus();
          shopNameController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: shopNameController.text.length,
          );
        });
      } else {
        focusShopName.unfocus();
      }
    });
  }

  void goToStep(ShopStep step) {
    final index = steps.indexOf(step);
    if (index == -1) return;

    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  ShopStep stepByIndex(int index) => steps[index];

  bool isCurrentStep(ShopStep s) => selectedStep.value == s;

  void onPageChanged(int index) {
    if (index < 0 || index >= steps.length) return;
    selectedStep.value = steps[index];

    switch (selectedStep.value) {
      case ShopStep.selectShop:
        titleBarConfig.value = titleBarConfig.value.copyWith(
            prevEnabled: false,
            prevBtnHide: true,
            nextBtnText: 'Next',
            descriptionText: 'Choose your business type:'
        );
        return;

      case ShopStep.inputShopName:
        titleBarConfig.value = titleBarConfig.value.copyWith(
            prevEnabled: true,
            prevBtnHide: false,
            nextEnabled: true,
            nextBtnHide: false,
            nextBtnText: 'Next',
            descriptionText: 'Fill out your shop name:'
        );
        return;
    }
  }


  @override
  void onReady() {
    super.onReady();
    configureTitleBar(TitleBarState.hidden());
    setSafeAreaColor(AppColors.primary);
    fetchShopList();
  }

  @override
  void onClose() {
    super.onClose();
    shopNameController.dispose();
    focusShopName.dispose();
  }

  Future<void> fetchShopList() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 300));
    startAnimateShimmer.value = true;
    try {
      final shopRepo = RepositoryLocator.shopRepo;
      final shops = await shopRepo.fetchAllShortBy('index');
      if (shops != null) {
        shopList.value = shops;
      }
      await Future.delayed(const Duration(seconds: 1));
      isLoading.value = false;
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> createShopOwner () async {
    try {
      isLoading.value = true;
      titleBarConfig.value = titleBarConfig.value.copyWith(
          prevEnabled: false,
          prevBtnHide: false,
          nextEnabled: false,
          nextBtnHide: false,
          descriptionText: ''
      );
      await Future.delayed(const Duration(milliseconds: 300));

      final createShopOwnerId = RepositoryLocator.shopOwnerRepo.newDocId();

      final List<ShopOwnerRole> ownerRole = [
        ShopOwnerRole(
            ownerUid: ControllerLocator.userController.userInfo.uid,
            ownerRole: "admin"
        ),
        ShopOwnerRole(
            ownerUid: "sssssss",
            ownerRole: "staff"
        )
      ];

      final List<String> ownerUids = ownerRole.map((e) => e.ownerUid).toList();

      ShopOwnerModel shopOwnerModel = ShopOwnerModel(
        shopId: createShopOwnerId,
        shopName: shopName.value,
        shopIcon: selectedShop.value?.shopIcon??'',
        ownerRoles: ownerRole,
        ownerUids: ownerUids,
        createdAt: Timestamp.now(),
      );

      final createSuccess = await RepositoryLocator.shopOwnerRepo.createWithId(shopOwnerModel.shopId, shopOwnerModel);
      await Future.delayed(const Duration(seconds: 1));
      if (createSuccess) {
        statusConfig.value = statusConfig.value.copyWith(
            message: 'Congrats!\nYou create a shop successfully!',
            isError: false,
            button: StatusViewButton(
                text: 'Go to shop list',
                onPressed: () {
                  Get.back(result: true);
                }
            )
        );
      } else {
        statusConfig.value = statusConfig.value.copyWith(
            message: 'Oops!\nSomething went wrong!',
            isError: true,
            button: StatusViewButton(
                text: 'Go to shop list',
                onPressed: () {
                  Get.back(result: true);
                }
            )
        );
      }

      //StatusScreen.launch(statusConfig.value);
      // ✅ Return success result with config to Home Screen
      Get.back(result: {
        'success': createSuccess,
        'config': statusConfig.value,
      });
    } finally {
      isLoading.value = false;
    }

  }
}
