import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';

import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import 'side_menu_controller.dart';

class SideMenuView extends BaseView<SideMenuController> {
  const SideMenuView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    controller;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        child: Column(
          children: [
            // Status Bar Spacer
            SizedBox(height: MediaQuery.of(context).padding.top),

            const Center(
              child: Text(
                'SideMenuView is working',
                style: TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
