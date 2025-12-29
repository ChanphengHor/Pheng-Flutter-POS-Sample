import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get.dart';

import '../common/title_bar_state.dart';

class UserRegisterController extends BaseController {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  @override
  void onReady() {
    super.onReady();

    configureTitleBar(TitleBarState.back(title: "Register"));

  }

}
