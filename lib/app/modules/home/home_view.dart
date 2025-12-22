import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../../../providers/app_manager_provider.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HomeView'),
        centerTitle: true,
      ),
      body: Center(
        child: Consumer(
          builder: (context, ref, _) {
            final appManager = ref.watch(appManagerProvider);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() => Text('UUID: ${controller.uuid.value}')),
                Text('User: ${appManager?.user.name}'),
              ],
            );
          },
        ),
      ),
    );
  }
}
