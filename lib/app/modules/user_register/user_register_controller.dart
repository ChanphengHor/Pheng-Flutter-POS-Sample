import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get.dart';

import '../../../util/get_dialog.dart';
import '../common/title_bar_state.dart';

class UserRegisterController extends BaseController {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final focusEmail = FocusNode();
  final focusPassword = FocusNode();
  final focusConfirmPassword = FocusNode();

  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  var isCompleteRegister = false.obs;

  @override
  void onReady() {
    super.onReady();
    configureTitleBar(TitleBarState.back(title: "Register"));
    focusEmail.requestFocus();
  }

  /// Register Method
  Future<void> onTapRegister(BuildContext context) async {

    if (emailController.text.isEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter email!',
          onConfirm: () => {
            focusEmail.requestFocus()
          }
      );
      return;
    }

    if (!GetUtils.isEmail(emailController.text)) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter valid email!',
          onConfirm: () => {
            focusEmail.requestFocus()
          }
      );
      return;
    }

    if (passwordController.text.isEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter your password!',
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
      return;
    }

    if (confirmPasswordController.text.isEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter your confirm password!',
          onConfirm: () => {
            focusConfirmPassword.requestFocus()
          }
      );
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      alertConfirm(
          title: 'Error',
          message: 'Passwords are not matched!',
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
      return;
    }

    if (passwordController.text.length < 6 || confirmPasswordController.text.length < 6) {
      alertConfirm(
          title: 'Error',
          message: 'Password length must be upper than 6 characters!',
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
      return;
    }

    try {
      FocusScope.of(context).unfocus();
      showLoading();

      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: confirmPasswordController.text,
      );
      final u = cred.user;
      if (u != null) {
        Get.back(result: (email: emailController.text.trim()));
      }
    } catch (e) {
      e.printError();
      var message = 'Register Failed';
      if (e is FirebaseAuthException) {
        message = e.message??message;
      }
      alertConfirm(
          title: 'Error',
          message: message,
          onConfirm: () => {
            focusPassword.requestFocus()
          }
      );
    } finally {
      hideLoading();
    }
  }

}
