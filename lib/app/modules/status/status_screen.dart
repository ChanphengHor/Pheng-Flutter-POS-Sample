import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/status/status_view.dart';
import 'package:flutter_pos_sample/app/modules/status/status_view_config.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import 'status_controller.dart';

class StatusScreen extends BaseView<StatusController> {
  const StatusScreen({super.key});

  @override
  void onResume() {
    super.onResume();
    controller.play();
  }

  @override
  Widget buildPage(BuildContext context) {
    return Obx(() {
      final statusViewConfig = controller.config.value;
      return StatusView(config: statusViewConfig);
    });
  }

  static Future<void> launch(StatusViewConfig config) async {
    await Get.toNamed(Routes.STATUS, arguments: config);
  }
}


///
/// class StatusView extends GetView<StatusController> {
//   final StatusViewConfig config;
//   const StatusView({super.key, required this.config});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: config.layoutBgColor,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SizedBox(
//               width: 148,
//               height: 148,
//               child: Lottie.asset(
//                 'assets/lottie/lottie_success.json',
//                 controller: controller.animationController,
//                 repeat: false,
//                 onLoaded: (composition) {
//                   controller.animationController.duration = composition.duration;
//                   controller.play();
//                 },
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               config.message,
//               style: TextStyle(
//                 fontSize: 24,
//                 color: config.messageColor,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
