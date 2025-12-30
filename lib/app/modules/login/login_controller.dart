
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/routes/app_pages.dart';
import 'package:flutter_pos_sample/extension/extension.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get.dart';

import '../../const/app_const.dart';
import '../../controllers/user_controller.dart';
import '../../entities/user.dart';
import '../common/title_bar_state.dart';

class LoginController extends BaseController {

  final focusUsername = FocusNode();
  final focusPassword = FocusNode();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final autoLogin = false.obs;

  bool get isUsernameEmpty => usernameController.text.isEmpty;
  bool get isPasswordEmpty => passwordController.text.isEmpty;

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

    if (isUsernameEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter username!',
          onConfirm: () => {
            focusUsername.requestFocus()
          }
      );
      return;
    }

    if (isPasswordEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter password!',
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
      return;
    }

    try {
      showLoading();

      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: usernameController.text.trim(),
        password: passwordController.text,
      );

      final u = cred.user;
      if (u != null) {

        // Create User from API response
        final user = User(
          id: u.uid.toSafeString(),
          name: u.displayName.toSafeString(),
          token: u.refreshToken.toSafeString(),
        );

        // Get controller and set user
        final userController = Get.find<UserController>();
        userController.setUser(user);
        Get.offAllNamed(Routes.HOME);
      } else {
        throw FirebaseAuthException(code: 'user-not-found');
      }

    } catch (e) {
      e.printError();
      var message = 'Login Failed';
      if (e is FirebaseAuthException) {
        message = 'Login Failed\nErrorcode: ${e.code}';
      }

      alertConfirm(
          title: 'Info',
          message: message,
          onConfirm: () => {
            focusUsername.requestFocus()
          }
      );
    } finally {
      hideLoading();
    }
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
