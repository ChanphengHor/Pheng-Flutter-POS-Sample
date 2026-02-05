import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';
import 'package:flutter_pos_sample/app/modules/shop_list/pager/input_shop_name_pager.dart';
import 'package:flutter_pos_sample/app/modules/shop_list/pager/select_shop_pager.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../status/status_view_config.dart';
import 'shop_list_controller.dart';

class ShopListView extends BaseView<ShopListController> {
  const ShopListView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Obx(() {
      final prevBtnHidden = controller.titleBarConfig.value.prevBtnHide;

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result){
          if (!didPop) {
            if (prevBtnHidden) {
              Get.back();
            } else {
              controller.goPrev();
            }
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.primary,
          body: _shopListGrid(),
        ),
      );
    });
  }

  ///
  /// final result = await Get.generalDialog<String>(
  //   pageBuilder: (_, __, ___) => ShopListScreen(),
  //   transitionDuration: const Duration(milliseconds: 300),
  //   transitionBuilder: (_, animation, __, child) {
  //     return SlideTransition(
  //       position: Tween(
  //         begin: const Offset(0, 1),
  //         end: Offset.zero,
  //       ).animate(animation),
  //       child: child,
  //     );
  //   },
  // );
  //
  // print('Selected shop: $result');
  Widget _shopListGrid() {
    return SafeArea(
      child:
      Obx(() {
        final steps = controller.steps;
        final selectedStep = controller.selectedStep;
        final titleBarConfig = controller.titleBarConfig.value;

        return Stack(
            children: [

              Column(
                children: [
                  Expanded(
                    child:
                    PageView(
                      controller: controller.pageController,
                      physics: NeverScrollableScrollPhysics(),
                      onPageChanged: (index) => controller.onPageChanged(index),
                      children: steps.map((s) {
                        switch (s) {
                          case ShopStep.selectShop:
                            return const SelectShopPager();
                          case ShopStep.inputShopName:
                            return const InputShopNamePager();
                        }
                      }).toList(),
                    ),
                  ),
                ],
              ),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Builder(
                  builder: (headerContext) {
                    void measureNow() {
                      final box = headerContext.findRenderObject() as RenderBox?;
                      if (box == null || !box.hasSize) return;

                      final h = box.size.height;

                      /// old = 96.0
                      /// new = 95.99
                      /// difference = 0.01
                      if ((controller.headerHeight.value - h).abs() > 0.5) {
                        controller.headerHeight.value = h;
                      }
                    }
                    // ✅ initial measurement (first frame)
                    WidgetsBinding.instance.addPostFrameCallback((_) => measureNow());

                    return NotificationListener<SizeChangedLayoutNotification>(
                      onNotification: (_) {
                        // ✅ re-measure when size changes
                        WidgetsBinding.instance.addPostFrameCallback((_) => measureNow());
                        return true;
                      },
                      child: SizeChangedLayoutNotifier( // 👈 IMPORTANT
                        child: Column(
                          children: [
                            TitleBar(
                              title: "Creating a shop",
                              showBackButton: false,
                              showXButton: false,
                              centerTitle: false,
                              backgroundColor: AppColors.colorPrimary90,
                              titleOptions: [
                                TitleOptions.left([
                                  IconButton(
                                    icon: const Icon(
                                        Icons.close, color: Colors.white),
                                    onPressed: Get.back,
                                    padding: EdgeInsets.zero,
                                  )
                                ]),
                                TitleOptions.right([
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (!titleBarConfig.prevBtnHide)

                                      /// Prev Button
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: titleBarConfig
                                                .prevEnabled
                                                ? Colors.white
                                                : Colors.white.withValues(
                                                alpha: 0.6),
                                            foregroundColor: AppColors.primary,
                                            disabledBackgroundColor: Colors
                                                .white
                                                .withValues(alpha: 0.6),
                                            disabledForegroundColor: AppColors
                                                .primary
                                                .withValues(alpha: 0.6),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: const Size(0, 0),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                            elevation: 0,
                                            shadowColor: Colors.transparent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius
                                                  .circular(8),
                                            ),
                                          ),
                                          onPressed: titleBarConfig.prevEnabled
                                              ? controller.goPrev
                                              : null,
                                          child: Text(
                                            "Prev",
                                            style: TextStyle(
                                              color: titleBarConfig.prevEnabled
                                                  ? AppColors.primary
                                                  : AppColors.primary
                                                  .withValues(
                                                  alpha: 0.6),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),

                                      const SizedBox(width: 8),

                                      /// Next Button
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: titleBarConfig
                                              .nextEnabled
                                              ? Colors.white
                                              : Colors.white.withValues(
                                              alpha: 0.6),
                                          foregroundColor: AppColors.primary,
                                          disabledBackgroundColor: Colors.white
                                              .withValues(alpha: 0.6),
                                          disabledForegroundColor: AppColors
                                              .primary
                                              .withValues(alpha: 0.6),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: const Size(0, 0),
                                          tapTargetSize: MaterialTapTargetSize
                                              .shrinkWrap,
                                          elevation: 0,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                8),
                                          ),
                                        ),
                                        onPressed: titleBarConfig.nextEnabled
                                            ? controller.onGoNext
                                            : null,
                                        child: Text(
                                          titleBarConfig.nextBtnText,
                                          style: TextStyle(
                                            color: titleBarConfig.nextEnabled
                                                ? AppColors.primary
                                                : AppColors.primary.withValues(
                                                alpha: 0.6),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                    ],
                                  )
                                ]),
                              ],
                            ),

                            Container(
                              color: AppColors.colorPrimary90,
                              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
                              width: double.infinity,
                              child: AnimatedSwitcher(
                                duration: Duration(milliseconds: 500),
                                transitionBuilder: (Widget child, Animation<double> animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  key: ValueKey(selectedStep.value),
                                  child: Text(
                                    titleBarConfig.descriptionText,
                                    textAlign: TextAlign.left,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ]
        );
      })
    );
  }



  static Future<({bool success, StatusViewConfig config})?> routeTo() async {
    final result = await Get.toNamed(Routes.SHOP_LIST);

    if (result is! Map<String, dynamic>) return null;

    return (
      success: result['success'] == true,
      config: result['config'] as StatusViewConfig,
    );
  }

}


/*Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.primary.withValues(alpha: 0.9),
                  ],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    // TODO: handle create
                  },
                  child: const Text(
                    "Create",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          )*/
