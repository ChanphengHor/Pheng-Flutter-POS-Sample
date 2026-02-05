import 'package:get/get.dart';

import '../../main_binding.dart';
import '../modules/admin/admin_binding.dart';
import '../modules/admin/admin_view.dart';
import '../modules/home/home_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/intro/intro_binding.dart';
import '../modules/intro/intro_view.dart';
import '../modules/login/login_binding.dart';
import '../modules/login/login_view.dart';
import '../modules/setting/setting_binding.dart';
import '../modules/setting/setting_view.dart';
import '../modules/shop_list/shop_list_binding.dart';
import '../modules/shop_list/shop_list_view.dart';
import '../modules/shop_owner/shop_owner_binding.dart';
import '../modules/shop_owner/shop_owner_view.dart';
import '../modules/shop_owner_detail/shop_owner_detail_binding.dart';
import '../modules/shop_owner_detail/shop_owner_detail_view.dart';
import '../modules/side_menu/side_menu_binding.dart';
import '../modules/side_menu/side_menu_view.dart';
import '../modules/status/status_binding.dart';
import '../modules/status/status_screen.dart';
import '../modules/user_register/user_register_binding.dart';
import '../modules/user_register/user_register_view.dart';
import '../modules/user_verify/user_verify_binding.dart';
import '../modules/user_verify/user_verify_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.INTRO;
  static final INITIAL_BINDING = MainBinding();

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.INTRO,
      page: () => const IntroView(),
      binding: IntroBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.SETTING,
      page: () => const SettingView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: _Paths.USER_REGISTER,
      page: () => const UserRegisterView(),
      binding: UserRegisterBinding(),
    ),
    GetPage(
      name: _Paths.USER_VERIFY,
      page: () => const UserVerifyView(),
      binding: UserVerifyBinding(),
    ),
    GetPage(
        name: _Paths.SIDE_MENU,
        page: () => const SideMenuView(),
        binding: SideMenuBinding(),
        transition: Transition.noTransition),
    GetPage(
      name: _Paths.SHOP_LIST,
      page: () => const ShopListView(),
      binding: ShopListBinding(),
      transition: Transition.downToUp, // “slide up”
      fullscreenDialog: true, // <-- key: Home won't do the weird push animation
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: _Paths.ADMIN,
      page: () => const AdminView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: _Paths.STATUS,
      page: () => StatusScreen(),
      transition: Transition.downToUp, // “slide up”
      fullscreenDialog: true, // <-- key: Home won't do the weird push animation
      binding: StatusBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_OWNER,
      page: () => const ShopOwnerView(),
      binding: ShopOwnerBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_OWNER_DETAIL,
      page: () => const ShopOwnerDetailView(),
      binding: ShopOwnerDetailBinding(),
    ),
  ];
}
