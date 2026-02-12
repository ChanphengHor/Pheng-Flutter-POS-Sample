import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/model/shop_model.dart';
import 'package:flutter_pos_sample/app/model/shop_owner_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/home/home_controller.dart';
import 'package:get/get.dart';

import '../../../util/utils.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import 'side_menu_controller.dart';

class SideMenuView extends BaseView<SideMenuController> {
  SideMenuView({super.key});
  final homeController = ControllerLocator.homeController;

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Obx(() {
        final selectedShop = homeController.currentOwnerShopSelected??ShopOwnerModel();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              SizedBox(
                width: double.infinity,
                height: 50,
                child: Row(
                  children: [
                    const SizedBox(width: 12),

                  _ManageShopChip(count: homeController.shopOwnerCount, onTap: () async {
                    await homeController.closeDrawer();
                    controller.gotoShopOwner();
                  }),

                    const Spacer(), // pushes close button to the right

                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: homeController.closeDrawer
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24,),

              Center(
                child: CachedNetworkImage(
                  imageUrl: selectedShop.shopIcon,
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    radius: 40,
                    backgroundImage: imageProvider,
                  ),
                  placeholder: (context, url) =>
                  const CircleAvatar(
                    radius: 40,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (context, url, error) =>
                  const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.person),
                  ),
                ),
              ),

              SizedBox(height: 8),

              Text(
                  selectedShop.shopName,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white
                  )
              ),

              SizedBox(height: 4),

              Text(
                  ControllerLocator.userController.userInfo.email,
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.8)
                  )
              ),
              SizedBox(height: 8),

              IntrinsicWidth(
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () {
                    controller.gotoShopOwnerDetail(selectedShop);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        children: [
                          Icon(Icons.edit_sharp, color: Colors.white, size: 11),
                          const SizedBox(width: 4),
                          Text('Edit Shop', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24),

              Expanded(
                child: Container(
                  width: double.infinity,
                  color: AppColors.colorFFFFFF,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          children: [
                            ListTile(title: const Text('Item 1'), onTap: () {
                              Get.toNamed(Routes.ADMIN);
                            }),
                            const ListTile(title: Text('Item 2')),
                            const ListTile(title: Text('Item 2')),
                            const ListTile(title: Text('Item 2')),
                          ],
                        ),
                      ),

                      Container(
                        height: 70,
                        width: double.infinity,
                        color: AppColors.colorF9F9F9,
                        // bar background
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: AppColors.colorE5E3E3,
                          borderRadius: BorderRadius.circular(8),
                          child: Obx(() =>
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () {
                                  if (controller.isOnline.value) {
                                    controller.onTapSignOut();
                                  } else {
                                    null;
                                  }
                                },
                                splashFactory: InkRipple.splashFactory,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Opacity(
                                    opacity: controller.isOnline.value ? 1.0 : 0.5,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.logout,
                                          color: Colors.black38,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          controller.isOnline.value ? 'Sign out' : 'Offline',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.red[300],
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ),
                        ),
                      )
                    ],
                  )
                ),
              ),
            ],
          );
        }
      ),
    );
  }
}
class _ManageShopChip extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _ManageShopChip({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = Colors.white.withValues(alpha: 0.35);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1.2),
          color: Colors.white.withValues(alpha: 0.08),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Count badge
            Container(
              height: 20,
              constraints: BoxConstraints(
                  minWidth: 20
              ),
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Center(
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'Manage Shop',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ],
        ),
      ),
    );
  }
}
