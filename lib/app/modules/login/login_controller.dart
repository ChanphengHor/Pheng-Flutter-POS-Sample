
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/providers/app_manager_provider.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';

class LoginController extends BaseController {

  final focusUsername = FocusNode();
  final focusPassword = FocusNode();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final autoLogin = false.obs;

  bool get isUsernameEmpty => usernameController.text.isEmpty;
  bool get isPasswordEmpty => passwordController.text.isEmpty;

  /// injected from the View (because View has ref)
  late Future<bool> Function(String email, String password) doLogin;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    focusUsername.requestFocus();
    usernameController.text = "test@gmail.com";
    passwordController.text = "12345678";
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// Entry point from the UI button
  Future<bool> onTapLogin(BuildContext context) async {
    FocusScope.of(context).unfocus();

    if (isUsernameEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter username!',
          onConfirm: () => {
            focusUsername.requestFocus()
          }
      );
      return false;
    }

    if (isPasswordEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter password!',
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
      return false;
    }

    try {
      showLoading();

      return await doLogin(usernameController.text, passwordController.text);

    } catch (e) {
      e.printError();
      if (e is FirebaseAuthException) {
        alertConfirm(
            title: 'Info',
            message: 'Login Failed\nErrorcode: ${e.code}',
            onConfirm: () => {
              focusUsername.requestFocus()
            }
        );
      }
      return false;
    } finally {
      hideLoading();
    }
  }
}
