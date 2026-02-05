import 'dart:ffi';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/model/shop_owner_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/di/controller_locator.dart';
import '../../theme/app_colors.dart';
import '../shop_list/pager/select_shop_pager.dart';
import 'shop_owner_controller.dart';

class ShopOwnerView extends BaseView<ShopOwnerController> {
  const ShopOwnerView({super.key});

  @override
  Widget buildPage(BuildContext context) {

    return Scaffold(
      body: Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: Column(
          children: [
            TitleBar(
              title: 'Your shop list',
              showBackButton: true,
              showXButton: false,
              centerTitle: true,
            ),

            Expanded(
              child: Obx(() {
                final listOwnerShop = controller.ownerShopList;
                final loading = controller.isLoading.value;

                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(0, 5, 0, 80),
                  itemCount: controller.isLoading.value ? 10 : listOwnerShop.length,
                  itemBuilder: (context, index) {
                    if (loading) return _listShimmer();
                    return _shopItem(index, listOwnerShop[index]);
                  },
                );
              })
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          controller.onCreateNewShop();
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _listShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // leading box
          Shimmer.fromColors(
            baseColor: AppColors.primary.withValues(alpha: 0.3),
            highlightColor: AppColors.primary.withValues(alpha: 0.5),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // text lines
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: AppColors.primary.withValues(alpha: 0.6),
                  highlightColor: AppColors.primary,
                  child: Container(
                    height: 14,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: AppColors.primary.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Shimmer.fromColors(
                  baseColor: AppColors.primary.withValues(alpha: 0.6),
                  highlightColor: AppColors.primary,
                  child: Container(
                    height: 14,
                    width: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: AppColors.primary.withValues(alpha: 0.6),
                    ),
                  )
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopItem(int index, ShopOwnerModel shopOwnerModel) {
    final role = shopOwnerModel.ownerRoles
        .where((e) => e.ownerUid == ControllerLocator.userController.userInfo.uid)
        .map((e) => e.ownerRole).firstOrNull ?? 'No Role';

    final isSelected = shopOwnerModel.isSelected;
    final shouldAnimate = controller.animateIndex.value == index;

    return Stack(
        children: [
          InkWell(
            onTap: () {
              controller.gotoShopOwnerDetail(shopOwnerModel);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: shopOwnerModel.shopIcon,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => iconPlaceholder(),
                      errorWidget: (context, url, error) => iconPlaceholder(),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // text lines
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shopOwnerModel.shopName),
                        const SizedBox(height: 8),
                        /*Text(
                      DateFormat('dd MMM yyyy, hh:mm a').format(
                        DateTime.fromMillisecondsSinceEpoch(shopOwnerModel.createdAt!.millisecondsSinceEpoch).toLocal(),
                      ),
                    )*/

                        Row(
                            children: [
                              Text(
                                  'Role:'
                              ),
                              Container(
                                margin: const EdgeInsets.only(left: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color
                                      : role.toLowerCase() == 'admin'
                                      ? AppColors.colorAdmin
                                      : role.toLowerCase() == 'staff'
                                      ? AppColors.colorStaff
                                      : AppColors.colorCashier,
                                ),
                                child: Text(
                                    '${role.capitalizeFirst}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white
                                    )
                                ),
                              )
                            ]
                        ),

                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedScale(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    scale: isSelected ? 1.0 : 0.0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isSelected ? 1.0 : 0.0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: AnimatedContainer(
                margin: EdgeInsetsDirectional.symmetric(horizontal: 8),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: shouldAnimate
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : Colors.transparent,
                ),
              ),
            ),
          ),
        ]
    );
  }
}
