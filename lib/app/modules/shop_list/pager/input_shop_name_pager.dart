import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/shop_list/pager/select_shop_pager.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../model/shop_model.dart';
import '../../../theme/app_colors.dart';
import '../../base/base_view.dart';
import '../shop_list_controller.dart';

class InputShopNamePager extends BaseView<ShopListController> {
  const InputShopNamePager({super.key});

  @override
  Widget buildPage(BuildContext context) {
    final headerTop = controller.headerHeight.value;
    final shopModel = controller.selectedShop.value?? ShopModel(shopId: 'N/A', shopName: 'N/A');
    final shopName = controller.shopName;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Padding(
        padding: EdgeInsets.fromLTRB(24, headerTop, 24, 0),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 80),
                  Text(
                    "Creating a shop...",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  CircularProgressIndicator(color: Colors.white),
                ],
              ),
            );
          }

          return Center(
              child: Column(
                children: [
                  SizedBox(height: 50),

                  ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: shopModel.shopIcon,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => iconPlaceholder(),
                      errorWidget: (context, url, error) => iconPlaceholder(),
                    ),
                  ),
                  SizedBox(height: 8),

                  Text(
                      shopName.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      )
                  ),

                  SizedBox(height: 50),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TextField(
                      controller: controller.shopNameController,
                      focusNode: controller.focusShopName,
                      autofocus: false,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: "Enter shop name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            );
        }),

      ),
    );
  }

}