import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:shimmer/shimmer.dart';

import '../../../theme/app_colors.dart';
import '../../base/base_view.dart';
import '../shop_list_controller.dart';

class SelectShopPager extends BaseView<ShopListController> {
  const SelectShopPager({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final shops = controller.shopList;
      final selectedIndex = controller.selectIndex.value;
      final headerTop = controller.headerHeight.value;
      final startAnimateShimmer = controller.startAnimateShimmer.value;

      if (isLoading) {
        return _buildShimmerGrid(startAnimateShimmer: startAnimateShimmer, top: headerTop);
      }

      if (shops.isEmpty) {
        return const Center(child: Text('No shops found'));
      }

      return GridView.builder(
        padding: EdgeInsets.only(
          top: headerTop,
          left: 16,
          right: 16,
          bottom: 80,
        ),
        itemCount: shops.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          mainAxisExtent: 130,
        ),
        itemBuilder: (context, index) {
          final isSelected = selectedIndex == index;

          return InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: () => controller.onShopItemClicked(index),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children:[
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: shops[index].shopIcon,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => iconPlaceholder(),
                          errorWidget: (context, url, error) => iconPlaceholder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        shops[index].shopName.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // overlay
                  Positioned.fill(
                    /// IgnorePointer is a widget that prevents its child from receiving any touch / pointer events
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        opacity: isSelected ? 1.0 : 0.0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // blue circle check badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IgnorePointer(
                      child: AnimatedScale(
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
                    ),
                  ),
                ]
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildShimmerGrid({required bool startAnimateShimmer,required double top}) {
    return GridView.builder(
      padding: EdgeInsets.only(
        top: top,
        left: 16,
        right: 16,
        bottom: 80,
      ),
      itemCount: 8,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        mainAxisExtent: 130,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Shimmer.fromColors(
            enabled: startAnimateShimmer,
            baseColor: AppColors.color6AAFEB,
            highlightColor: Colors.grey[100]!,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 80,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget iconPlaceholder() {
  return Container(
    width: 64,
    height: 64,
    color: Colors.grey[300],
    child: Container(
      width: 32,
      height: 32,
      color: Colors.grey[400],
    ),
  );
}