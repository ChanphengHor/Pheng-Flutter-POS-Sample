import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get_utils/src/extensions/dynamic_extensions.dart';

import '../../../util/get_dialog.dart';
import '../common/title_bar_state.dart';

class UserVerifyController extends BaseController {

  @override
  void onReady() {
    super.onReady();
    configureTitleBar(TitleBarState.back(title: ""));
  }

  void verifyEmail() async {
    try {
      showLoadingDialog();
      final u = FirebaseAuth.instance.currentUser;
      await u?.sendEmailVerification();
    } catch (e) {
      e.printError();
      var message = 'Verify Email Failed';
      if (e is FirebaseAuthException) {
        message = e.message ??'Verify Email Failed';
      }
      alertConfirm(
          title: 'Error',
          message: message,
          onConfirm: () => {

          }
      );
    } finally {
      hideLoadingDialog();
    }
  }
}
