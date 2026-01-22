import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/controllers/text_field_controller.dart';
import 'package:flutter_pos_sample/app/core/di/repository_locator.dart';
import 'package:flutter_pos_sample/app/model/user_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:get/get.dart';

import '../../../util/get_dialog.dart';
import '../common/title_bar_state.dart';

class UserRegisterController extends BaseController {

  late final TextFieldController userNameController;
  late final TextFieldController emailController;
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final focusPassword = FocusNode();
  final focusConfirmPassword = FocusNode();

  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  var isCompleteRegister = false.obs;

  @override
  void onInit() {
    super.onInit();
    userNameController = TextFieldController(
      debounceDuration: 500,
      validateOnDebounce: true, // ✅ real-time after typing stops
      validator: validateUsername
    );

    emailController = TextFieldController(
        debounceDuration: 500,
        validator: validateEmail
    );
  }

  // Validators
  Future<bool> validateUsername(String username) async {
    final normalized = username.trim();

    if (normalized.length < 3) {
      throw Exception('Username must be at least 3 characters');
    }

    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(normalized)) {
      throw Exception('Only lowercase letters, numbers, underscores allowed!');
    }

    final exists = await RepositoryLocator.userRepo.findUserByUsername(normalized);
    if (exists) {
      throw Exception('Username already taken');
    }

    return true;
  }

  // Validators
  Future<bool> validateEmail(String email) async {
    final normalized = email.trim();

    if (!GetUtils.isEmail(normalized)) {
      throw Exception('Invalid email!');
    }

    UserModel? exists = await RepositoryLocator.userRepo.findUserBy(UserModel.kEmail, normalized);
    if (exists != null) {
      if (email.toLowerCase() == exists.email.toLowerCase()) {
        throw Exception('Email already registered!');
      }
    }

    return true;
  }

  @override
  void onReady() {
    super.onReady();
    configureTitleBar(TitleBarState.back(title: "Register"));
    userNameController.focusNode.requestFocus();
  }

  /// Register Method
  Future<void> onTapRegister(BuildContext context) async {

    if (emailController.controller.text.isEmpty) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter email!',
          onConfirm: () => {
            emailController.focusNode.requestFocus()
          }
      );
      return;
    }

    if (!GetUtils.isEmail(emailController.controller.text)) {
      alertConfirm(
          title: 'Error',
          message: 'Please enter valid email!',
          onConfirm: () => {
            emailController.focusNode.requestFocus()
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
      showLoadingDialog();

      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.controller.text.trim(),
        password: confirmPasswordController.text,
      );

      final user = UserModel(
        uid: cred.user?.uid ?? "Error_UUID",
        username: userNameController.controller.text.trim(),
        email: emailController.controller.text.trim(),
        isEnabled: false,
      );

      final u = cred.user;
      if (u != null) {
        final successReg = await RepositoryLocator.userRepo.createWithId(user.uid, user);
        DevLog.eWithTag("Register User", successReg);
        if (successReg) {
          Get.back(result: (email: emailController.controller.text.trim()));
        } else {
          await u.delete();
          alertConfirm(
              title: 'Error',
              message: "Registration Failed!",
              onConfirm: () => {
                focusPassword.requestFocus()
              }
          );
        }
      }
    } catch (e) {
      e.printError();
      var message = 'Registration Failed!';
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
      hideLoadingDialog();
    }
  }

}
