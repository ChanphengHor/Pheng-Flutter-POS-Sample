import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

import '../../core/di/repository_locator.dart';
import '../../model/shop_model.dart';
import '../../theme/app_colors.dart';

enum ShopStep { selectShop, inputShopName }

class ShopListController extends BaseController {
  final startAnimateShimmer = false.obs;
  final selectedStep = ShopStep.selectShop.obs;
  final steps = <ShopStep>[ShopStep.selectShop, ShopStep.inputShopName].obs;

  final shopList = <ShopModel>[].obs;

  int get currentIndex => selectedStep.value.index;
  int get pageCount => steps.length;

  final selectedShop = Rxn<ShopModel>();
  final selectIndex = (-1).obs;

  // PageController for PageView
  final pageController = PageController();

  var headerHeight = 100.0.obs;

  // View for input Shop name
  final shopNameController = TextEditingController();
  final focusShopName = FocusNode();

  // Inputting Shop name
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

  void selectShopIndex(int index) {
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
      } else {
        focusShopName.unfocus();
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

  bool isCurrentStep(ShopStep s) => selectedStep.value == s;

  void onPageChanged(int index) {
    selectedStep.value = steps[index];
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

}
