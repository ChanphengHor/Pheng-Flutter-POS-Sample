import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import 'package:get/get.dart';

import '../../../util/shared_pref.dart';
import '../../core/const/app_const.dart';
import '../../routes/app_pages.dart';

class IntroController extends BaseController {
  Worker? _worker;

  @override
  void onReady() {
    super.onReady();
    _listenAndRoute();
  }

  Future<void> _listenAndRoute() async {
    final isAutoLogin = await SharedPref.getBool(AppConst.keyAutoLogin);
    await Future.delayed(Duration(seconds: isAutoLogin ? 1 : 3));

    if (isAutoLogin) {
      final auth = ControllerLocator.authController;

      // If already resolved, route immediately
      if (auth.authReady.value) {
        DevLog.e("authReady already true");
        Get.offAllNamed(auth.user.value != null ? Routes.HOME : Routes.LOGIN);
        return;
      }

      _worker = ever<bool>(auth.authReady, (ready) {
        DevLog.e("authReady changed: $ready");
        if (!ready) return;
        _worker?.dispose();
        auth.onLoginRoute(auth.user.value);
      });
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
