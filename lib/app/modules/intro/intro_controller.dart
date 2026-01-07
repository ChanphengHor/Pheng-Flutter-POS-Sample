import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/shared_pref.dart';
import 'package:get/get.dart';

import '../../../extension/extension.dart';
import '../../const/app_const.dart';
import '../../controllers/user_controller.dart';
import '../../model/user_model.dart';
import '../../routes/app_pages.dart';

class IntroController extends BaseController {
  final auth = Get.find<UserController>();

  @override
  void onReady() {
    super.onReady();
    _listenAndRoute();
  }

  Future<void> _listenAndRoute() async {
    final isAutoLogin = await SharedPref.getBool(AppConst.keyAutoLogin);
    await Future.delayed(Duration(seconds: isAutoLogin ? 1 : 3));

    // Wait for Firebase to restore session (returns User? even if null)
    final u = await FirebaseAuth.instance.authStateChanges().first;

    if (u != null && isAutoLogin) {

      final user = UserModel(
        uid : u.uid.toSafeString(),
        email: (u.email ?? '').toSafeString(),
      );

      Get.find<UserController>().setUserInfo(user);
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
