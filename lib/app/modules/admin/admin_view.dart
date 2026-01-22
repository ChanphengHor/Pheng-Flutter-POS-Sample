import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';

import 'package:get/get.dart';

import 'admin_controller.dart';

class AdminView extends BaseView<AdminController> {
  const AdminView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    controller;
    return Scaffold(
      appBar: AppBar(
        title: const Text('AdminView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'AdminView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
