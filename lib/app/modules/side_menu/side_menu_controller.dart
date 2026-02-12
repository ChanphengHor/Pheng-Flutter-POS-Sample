import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../util/shared_pref.dart';
import '../../controllers/user_controller.dart';
import '../../core/const/app_const.dart';
import '../../model/shop_owner_model.dart';
import '../../routes/app_pages.dart';
import '../common/title_bar_state.dart';
import '../status/status_screen.dart';

class SideMenuController extends BaseController {
  final RxBool isOnline = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  StreamSubscription<InternetStatus>? _netSub;

  @override
  void onReady() {
    super.onReady();
    //setStatusBarTheme(ThemeController.statusBarDarkIcons);
    configureTitleBar(TitleBarState.hidden());
  }

  @override
  void onInit() {
    super.onInit();

    // Real internet status (best signal)
    _netSub = InternetConnection().onStatusChange.listen((status) {
      isOnline.value = (status == InternetStatus.connected);
    });

    // Optional: also react quickly to "none"
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.contains(ConnectivityResult.none)) {
        isOnline.value = false;
      }
    });
  }

  Future<void> gotoShopOwnerDetail(ShopOwnerModel shopOwnerModel) async {
    final result = await Get.toNamed(
      Routes.SHOP_OWNER_DETAIL,
      arguments: shopOwnerModel,
    );
  }

  @override
  void onClose() {
    _connSub?.cancel();
    _netSub?.cancel();
    super.onClose();
  }

  Future<void> gotoShopOwner() async {
    final result = await Get.toNamed(Routes.SHOP_OWNER);

    if (result != null && result is Map<String, dynamic>) {
      final success = result['success'] ?? false;
      final config = result['config'];

      if (success && config != null) {
      }
    }
  }

  Future<void> onTapSignOut() async {
    alertConfirm(
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?\nYou may need to login again with internet!',
        actionsBuilder : (handle) => [
          TextButton(
            onPressed: handle.dismiss,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // popup dismiss
              handle.dismiss();

              // Disable auto-login explicitly
              await SharedPref.setBool(AppConst.keyAutoLogin, false);

              // Clear local user state if you keep one
              ControllerLocator.authController.signOut();
              ControllerLocator.userController.logout();

              // Sign out from Firebase
              await FirebaseAuth.instance.signOut();

              // Let authStateChanges / Intro routing handle navigation
              Get.offAllNamed(Routes.LOGIN);
            },
            child: const Text('Sign Out'),
          ),
        ]
    );

  }
}
