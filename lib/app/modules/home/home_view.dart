import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/side_menu/side_menu_view.dart';
import 'package:flutter_pos_sample/app/theme/app_colors.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import '../common/title_bar.dart';
import '../side_menu/side_menu_controller.dart';
import 'home_controller.dart';

class HomeView extends BaseView<HomeController> {
  const HomeView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    var auth = Get.find<UserController>();
    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawerEnableOpenDragGesture: false,
      drawer: Drawer(
        width: MediaQuery.of(context).size.width,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        elevation: 0,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeLeft: true,
          removeRight: true,
          removeBottom: true,
          child: ColoredBox(
            color: AppColors.primary, // Drawer Status bar color
            child: Column(
              children: [
                SizedBox(
                  height: MediaQueryData.fromView(View.of(context)).padding.top,
                ),
                Expanded(
                  child: GetBuilder<SideMenuController>(
                    init: SideMenuController(),
                    builder: (_) => const SideMenuView(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      onDrawerChanged: (isOpened) => {
        //controller.setStatusBarTheme(
        //    (isOpened) ? ThemeController.statusBarDarkIcons : ThemeController.statusBarLightIcons
        //)
      },
      body: Container(
        color: AppColors.backgroundColor,
        child: Column(
          children: [
            Obx(() {
              final hasShop = controller.shopOwnerList.isNotEmpty;
              return TitleBar(
                title: _manageTitle(!hasShop),
                showBackButton: false,
                showXButton: false,
                centerTitle: hasShop,
                titleOptions: [
                  TitleOptions.left(
                    _manageLeftTitleOptions(!hasShop),
                  )
                ],
              );
            }),

            Expanded(
              child: Obx(() {
                final hasShop = controller.shopOwnerList.isNotEmpty;
                return RefreshIndicator(
                  onRefresh: () async {
                    //await controller.fetchShopOwners(); // <-- your API / reload method
                    await Future.wait([
                      Future.delayed(const Duration(seconds: 100)),
                      // keep indicator at least 1s
                    ]);
                  },
                  child: hasShop ? _gogo() : _gogoEmptyView(),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _manageTitle(bool hasShop) =>
      (hasShop) ? 'getSelectedShop' : 'Choose your business';

  List<Widget> _manageLeftTitleOptions(bool hasShop) {
    if (hasShop) {
      return [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: controller.openDrawer,
          padding: EdgeInsets.zero,
        ),
      ];
    } else {
      return const []; // no widgets
    }
  }

  Widget _gogo() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return const Center(child: Text('Gogo'));
    });
  }

  Widget _gogoEmptyView() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Add this
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/no_shop_found.png', width: double.infinity)
              ),
            ),

            SizedBox(height: 48),

            ElevatedButton(onPressed: controller.gotoShopList,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // Optional: rounded corners
                  ),
                ),
                child: const Text('Create a business')
            )
          ],
        ),
      );
    });
  }
}
