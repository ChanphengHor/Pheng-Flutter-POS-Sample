import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/extension/extension.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeView'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => Text('UUID: ${userController.user.id.toSafeString()}')),
            ElevatedButton(onPressed: () {
            }, child: const Text('Logout')),
          ],
        ),
      ),
    );
  }
}
