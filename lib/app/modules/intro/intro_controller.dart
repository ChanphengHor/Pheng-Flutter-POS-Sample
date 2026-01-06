import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:flutter_pos_sample/util/shared_pref.dart';
import 'package:get/get.dart';

import '../../../extension/extension.dart';
import '../../const/app_const.dart';
import '../../controllers/user_controller.dart';
import '../../entities/user_model.dart';
import '../../routes/app_pages.dart';

class IntroController extends BaseController {
  final auth = Get.find<UserController>();
  bool _navigated = false;

  @override
  void onReady() {
    super.onReady();
    DevLog.e("here");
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


  Future<void> _init() async {
    // final isAutoLogin = await SharedPref.getBool(AppConst.keyAutoLogin);
    //
    // // Splash timing
    // final delay = Duration(seconds: isAutoLogin ? 1 : 3);
    // await Future.delayed(delay);
    //
    // // If user doesn't want auto-login, go login
    // if (!isAutoLogin) {
    //   Get.offNamed(Routes.LOGIN);
    //   return;
    // }
    //
    // // Firebase session restore (works offline after first login)
    // final u = FirebaseAuth.instance.currentUser;
    //
    // if (u != null) {
    //   // Optional: set your UserInfo in controller from Firebase user
    //   final user = UserModel(
    //     id: u.uid.toSafeString(),
    //     email: (u.email ?? '').toSafeString(),
    //     name: u.displayName.toSafeString(),
    //   );
    //   Get.find<UserController>().setUserInfo(user);
    //   Get.offNamed(Routes.HOME);
    // } else {
    //   Get.offNamed(Routes.LOGIN);
    // }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
