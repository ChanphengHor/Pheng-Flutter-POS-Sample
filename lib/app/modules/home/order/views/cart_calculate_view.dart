import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../../theme/app_colors.dart';
import '../../home_controller.dart';
import '../items/cart_list_item.dart';

class CartCalculateView extends StatelessWidget {
  final HomeController controller;
  final ScrollController scrollController;

  const CartCalculateView({
    super.key,
    required this.scrollController,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Order',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Cart Items - Use Flexible or Expanded
            Flexible(
              child: Obx(() => ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: controller.cartItems.length,
                itemBuilder: (context, index) {
                  final item = controller.cartItems[index];
                  return CartListItem(item: item, controller: controller);
                },
              )),
            ),

            // Summary and Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Obx(() => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SummaryRow(label: 'Subtotal', value: controller.subtotal),
                  const SizedBox(height: 8),
                  SummaryRow(label: 'Tax (10%)', value: controller.tax),
                  const Divider(height: 24),
                  SummaryRow(
                    label: 'Total',
                    value: controller.total,
                    isTotal: true,
                  ),
                  const SizedBox(height: 16),
                ],
              )),
            ),
          ],
        ),
        // Loading overlay (ONLY when needed)
        Obx(() {
          final loading = controller.isLoading.value; // <-- your RxBool
          if (!loading) return const SizedBox.shrink();

          return Positioned.fill(
            child: AbsorbPointer(
              absorbing: true,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.7),
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ),
          );

        }),
      ]
    );
  }
}