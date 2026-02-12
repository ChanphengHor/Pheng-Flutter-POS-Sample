import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/home/home_controller.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../../theme/app_colors.dart';

class SelectForPaymentView extends StatelessWidget {
  final double total;
  final HomeController homeController;
  const SelectForPaymentView({super.key, required this.homeController, required this.total});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.payment,
                size: 64,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildPaymentButton(
                icon: Icons.money,
                label: 'Cash',
                onTap: () {
                  homeController.goNextStep();
                },
              ),
              const SizedBox(height: 12),
              _buildPaymentButton(
                icon: Icons.credit_card,
                label: 'Card',
                onTap: () {
                  homeController.goNextStep();
                },
              ),
              const SizedBox(height: 12),
              _buildPaymentButton(
                icon: Icons.qr_code_scanner,
                label: 'QR Code',
                onTap: () {
                  homeController.goNextStep();
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Total: \$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        // Loading overlay (ONLY when needed)
        Obx(() {
          final loading = homeController.isLoading.value; // <-- your RxBool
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

  Widget _buildPaymentButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
