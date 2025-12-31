import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import '../../controllers/theme_controller.dart';
import '../common/title_bar_state.dart';

class SideMenuController extends BaseController {

  @override
  void onReady() {
    super.onReady();
    setStatusBarTheme(ThemeController.statusBarDarkIcons);
    configureTitleBar(TitleBarState.hidden());
  }
}
