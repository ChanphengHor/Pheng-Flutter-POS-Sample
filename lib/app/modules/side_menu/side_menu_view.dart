import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import 'side_menu_controller.dart';

class SideMenuView extends BaseView<SideMenuController> {
  const SideMenuView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    controller;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [

          SizedBox(
            width: double.infinity,
            height: 50,
            child: Row(
              children: [
                const SizedBox(width: 12),

                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    controller.gotoShopOwner();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Shop Name',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(), // pushes close button to the right

                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: Get.back,
                ),
              ],
            ),
          ),

          SizedBox(height: 24,),

          Center(
            child: CachedNetworkImage(
              imageUrl: 'https://www.pngall.com/wp-content/uploads/5/Profile-Male-PNG.png',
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

          SizedBox(height: 10),

          Text(
              'Shop Name',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white
              )
          ),

          SizedBox(height: 4),

          Text(
              'chanpheng123@gmail.com',
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.white
              )
          ),
          
          SizedBox(height: 50),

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
      ),
    );
  }
}
