import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/util/utils.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../../theme/app_colors.dart';
import '../../home_controller.dart';
import 'checkout_step.dart';

class BottomButtons extends StatelessWidget {
  final HomeController controller;

  const BottomButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final step = controller.checkoutStep.value;
      final isCart = step == CheckoutStep.cart;
      final isLoading = controller.isLoading.value;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16 + 8),
        child: SizedBox(
          height: 46,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Calculate widths based on flex ratios
              final totalFlex = isCart ? 3 : 4; // 1+2 or 2+2
              final leftFlex = isCart ? 1 : 2;
              final rightFlex = 2;

              //- 12 = Subtract the gap between buttons (12px spacing)
              final leftWidth = (constraints.maxWidth - 12) * (leftFlex / totalFlex);
              var rightWidth = (constraints.maxWidth - 12) * (rightFlex / totalFlex);

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: isGonePrevButton() ? 0 : leftWidth,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isGonePrevButton() ? 0 : 1,
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          begin: Colors.blue,
                          end: prevButtonColor(controller),
                        ),
                        duration: const Duration(milliseconds: 400),
                        builder: (BuildContext context, Color? value, Widget? child) {
                          return ElevatedButton(
                            onPressed: () {
                              if (isLoading) return;
                              if (step == CheckoutStep.cart) {
                                controller.clearCart();
                                Navigator.pop(context);
                              } else {
                                controller.goPreviousStep();
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: value,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              side: BorderSide(
                                  color : (step == CheckoutStep.cart)
                                      ? Colors.transparent
                                      : AppColors.primary
                              ),
                              elevation: 1,
                              foregroundColor: (step == CheckoutStep.cart)
                                  ? Colors.white
                                  : Colors.grey
                            ),
                            child: child,
                          );
                      },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            isCart ? 'Clear' : 'Back',
                            key: ValueKey(isCart),
                            style: TextStyle(
                              color: (step == CheckoutStep.cart)
                                  ? Colors.white
                                  : AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: rightWidth,
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(
                        begin: AppColors.primary,
                        end: (isDisabledNextButton()) ? AppColors.primary.withValues(alpha: 0.4) : AppColors.primary,
                      ),
                      duration: const Duration(milliseconds: 500),
                      builder: (BuildContext context, Color? value, Widget? child) {
                        return ElevatedButton(
                          onPressed: isDisabledNextButton()
                              ? null
                              : () {
                            if (step == CheckoutStep.confirm) {
                              Navigator.pop(context);
                              controller.processPayment();
                            } else {
                              controller.goNextStep();
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: value,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 1,
                            foregroundColor: Colors.white,
                          ),
                          child: child,
                        );
                      },
                      child: Text(
                        buttonNextTitle(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    });
  }

  Color prevButtonColor(HomeController controller) {
    final step = controller.checkoutStep.value;
    final alpha = controller.isLoading.value ? 0.5 : 1.0;

    switch (step) {
      case CheckoutStep.cart:
        return Colors.red.withValues(alpha: alpha);

      case CheckoutStep.selectPayment:
        return Colors.white.withValues(alpha: alpha);

      case CheckoutStep.confirm:
        return Colors.white.withValues(alpha: alpha);
    }
  }

  bool isGonePrevButton() {
    final step = controller.checkoutStep.value;
    switch (step) {
      case CheckoutStep.cart:
        return false;

      case CheckoutStep.selectPayment:
        return false;

      case CheckoutStep.confirm:
        return true;
    }
  }

  bool isDisabledNextButton() {
    final step = controller.checkoutStep.value;
    if (controller.isLoading.value) return true;
    switch (step) {
      case CheckoutStep.cart:
        return false;

      case CheckoutStep.selectPayment:
        return true;

      case CheckoutStep.confirm:
        return false;
    }
  }

  String buttonNextTitle() {
    final step = controller.checkoutStep.value;
    switch (step) {
      case CheckoutStep.cart:
        return "Pay Now";

      case CheckoutStep.selectPayment:
        return 'Next';

      case CheckoutStep.confirm:
        return "Done";
    }
  }

}