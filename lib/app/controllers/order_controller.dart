import 'package:flutter_pos_sample/app/controllers/setting_controller.dart';
import 'package:flutter_pos_sample/app/controllers/user_controller.dart';
import 'package:get/get.dart';

import '../entities/order.dart';
import 'cart_controller.dart';

class OrderController extends GetxController {
  void createOrder() {
    // Access other controllers
    final userController = Get.find<UserController>();
    final cartController = Get.find<CartController>();
    final settingsController = Get.find<SettingController>();

    if (!userController.isLoggedIn) {
      Get.snackbar('Error', 'Not logged in');
      return;
    }

    final order = Order(
      userId: userController.userInfo!.uid,
      items: cartController.cartItems,
      language: settingsController.language.value,
    );

    // Process order
    print('Creating order: ${order.items.length} items');

    // Clear cart after order
    cartController.clearCart();
  }
}