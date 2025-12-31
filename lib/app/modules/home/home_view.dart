import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/side_menu/side_menu_view.dart';
import 'package:flutter_pos_sample/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../controllers/theme_controller.dart';
import '../common/title_bar.dart';
import '../side_menu/side_menu_controller.dart';
import 'home_controller.dart';

class HomeView extends BaseView<HomeController> {
  const HomeView({super.key});

  @override
  Widget buildPage(BuildContext context) {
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
            color: AppColors.backgroundColor, // Drawer Status bar color
            child: Column(
              children: [
                SizedBox(height: MediaQueryData.fromView(View.of(context)).padding.top),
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
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
      onDrawerChanged: (isOpened) => {
        controller.setStatusBarTheme(
            (isOpened) ? ThemeController.statusBarDarkIcons : ThemeController.statusBarLightIcons
        )
      },
      body: Container(
        color: AppColors.backgroundColor,
        child: Column(
          children: [

            TitleBar(
              title: "Meow POS",
              showBackButton: false,
              showXButton: false,
              titleOptions: TitleOptions.left(
                  [
                    IconButton(
                      icon: Icon(Icons.menu, color: Colors.white),
                      onPressed: controller.openDrawer,
                      padding: EdgeInsets.zero,
                    )
                  ]
              ),
            ),

            Text(
              'HomeView is working',
              style: TextStyle(fontSize: 20),
            ),

            SizedBox(height: 50),

            InkWell(
              onTap: () => controller.onTapMenu(),
              child: Text(
                'Open Menu',
                style: TextStyle(fontSize: 20),
              ),
            )
          ],
        ),
      ),
    );
  }
}
