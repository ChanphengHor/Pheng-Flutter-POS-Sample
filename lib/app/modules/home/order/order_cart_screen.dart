import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/home/order/views/cart_calculate_view.dart';
import 'package:flutter_pos_sample/app/modules/home/order/views/order_confirm_view.dart';
import 'package:flutter_pos_sample/app/modules/home/order/views/select_for_payment_view.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../base/base_view.dart';
import '../home_controller.dart';
import 'items/bottom_buttons.dart';
import 'items/checkout_step.dart';

class OrderCartScreen extends BaseView<HomeController> {
  const OrderCartScreen({super.key});

  static void show(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.4),
        barrierDismissible: false,
        pageBuilder: (context, animation, secondaryAnimation) {
          return const OrderCartScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            )),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () {

        },
        child: Container(
          color: Colors.transparent,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Obx(() {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top,
                    minHeight: 160,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: _buildContent(context),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final step = controller.checkoutStep.value;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              child: _buildStepContent(step),
            ),
          ),
        ),

        if (step != CheckoutStep.confirm)
          BottomButtons(controller: controller),
      ],
    );
  }

  Widget _buildStepContent(CheckoutStep step) {
    switch (step) {
      case CheckoutStep.cart:
        return CartCalculateView(
          key: const ValueKey('cart'),
          scrollController: ScrollController(),
          controller: controller,
        );
      case CheckoutStep.selectPayment:
        return SelectForPaymentView(
          key: const ValueKey('payment'),
          total: controller.total,
          homeController: controller,
        );
      case CheckoutStep.confirm:
        return OrderConfirmView(
          key: const ValueKey('confirm'),
          total: controller.total,
          homeController: controller,
        );
    }
  }
}

