
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/routes/app_pages.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import '../../entities/user_model.dart';
import '../common/title_bar_state.dart';

class LoginController extends BaseController {

  final focusUsername = FocusNode();
  final focusPassword = FocusNode();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final autoLogin = false.obs;

  @override
  void onInit() {
    super.onInit();
    print("ProductController onInit");
  }

  @override
  void onReady() {
    super.onReady();

    configureTitleBar(TitleBarState.titleOnly(title: "Login"));

    // Focus only when controller is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusUsername.requestFocus();
      usernameController.text = "chanpheng123@gmail.com";
      passwordController.text = "123456";
    });
  }

  @override
  void onClose() {
    focusUsername.dispose();
    focusPassword.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  /// Entry point from the UI button
  void onTapLogin(BuildContext context) async {
    FocusScope.of(context).unfocus();
    Get.find<UserController>().onLoginByEmailPassword(
      usernameController.text, passwordController.text, autoLogin.value,
      onEmailEmpty: () {
        alertConfirm(
            title: 'Error',
            message: 'Please enter username!',
            onConfirm: () => {
              focusUsername.requestFocus()
            }
        );
      },
      onPasswordEmpty: () {
        alertConfirm(
            title: 'Error',
            message: 'Please enter password!',
            onConfirm: () => {
              focusPassword.requestFocus()
            }
        );
      },
      onLoading: (bool isLoading) {
        if (isLoading) {
          showLoading();
        } else {
          hideLoading();
        }
      },
      onLoginSuccess: (UserModel user) {
        Get.offAllNamed(Routes.HOME);
      },
      onOfflineLoginSuccess: (UserModel user) {
        Get.offAllNamed(Routes.HOME);
      },
      onLoginError: (String message) {
        alertConfirm(
            title: 'Error',
            message: message,
            onConfirm: () => {
              focusUsername.requestFocus()
            }
        );
      },
    );
  }

  Future<void> onTapRegister() async {
    focusUsername.unfocus();
    focusPassword.unfocus();
    final result = await Get.toNamed(Routes.USER_REGISTER);
    if (result != null) {
      final email = result.email;
      usernameController.text = email;
      passwordController.text = "";
      focusPassword.requestFocus();
    }
  }
}
