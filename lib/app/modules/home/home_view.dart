import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/side_menu/side_menu_view.dart';
import 'package:flutter_pos_sample/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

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
                title: _manageTitle(hasShop),
                showBackButton: false,
                showXButton: false,
                centerTitle: false,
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
                    await Future.wait([
                      Future.delayed(const Duration(seconds: 1)), // keep indicator visible
                      // controller.fetchShopOwners(),
                    ]);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeIn,
                    switchOutCurve: Curves.easeOut,
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: hasShop
                        ? KeyedSubtree(
                      key: const ValueKey('shopList'),
                      child: _shopOwnerList(),
                    )
                        : KeyedSubtree(
                      key: const ValueKey('emptyView'),
                      child: _emptyView(),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _manageTitle(bool hasShop) => (hasShop) ? controller.currentOwnerShopSelected?.shopName??'' : 'Choose your business';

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
      return [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: controller.openDrawer,
          padding: EdgeInsets.zero,
        ),
      ];
    }
  }

  Widget _shopOwnerList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return const Center(child: Text('Gogo'));
    });
  }

  Widget _emptyView() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSlide(
              offset: controller.isShowingTextNotFound.value
                  ? const Offset(0, 0)
                  : const Offset(0, 0.2),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: controller.isShowingTextNotFound.value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: Transform.translate(
                  offset: const Offset(-14, 110),
                  child: const Text(
                    'No Shop found!',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SizedBox(
                width: 300,
                height: 300,
                child: Transform.scale(
                  scale: 1.3,
                  child: Lottie.asset(
                    'assets/lottie/lottie_searching_items.json',
                    fit: BoxFit.contain,
                    controller: controller.animLoadingController,
                    repeat: true,
                    onLoaded: (composition) {
                      controller.animLoadingController.duration = composition.duration;
                      controller.playAnimNotFound();
                    },
                  ),
                ),
              ),
            ),

            /// Because of Lottie widget has padding vertical
            Transform.translate(
              offset: const Offset(0, -24),
              child: IgnorePointer(
                ignoring: !controller.isShowingTextNotFound.value,
                child: AnimatedScale(
                  alignment: Alignment.center,
                  scale: controller.isShowingTextNotFound.value ? 1 : 0.8,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: AnimatedOpacity(
                    opacity: controller.isShowingTextNotFound.value ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        controller.gotoShopList();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Create a business'),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      );
    });
  }
}
