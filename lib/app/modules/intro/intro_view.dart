import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';

import 'intro_controller.dart';

class IntroView extends BaseView<IntroController> {
  const IntroView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('IntroView'),
        centerTitle: true,
        backgroundColor: Colors.black,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light, // Android
          statusBarBrightness: Brightness.dark, // iOS
        ),
      ),
      body: const Center(
        child: Text(
          'Intro',
          style: TextStyle(color: Colors.white, fontSize: 30),
        ),
      ),
    );
  }
}
