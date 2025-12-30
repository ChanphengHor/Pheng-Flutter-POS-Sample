import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';

import 'package:get/get.dart';

import 'user_register_controller.dart';

class UserRegisterView extends BaseView<UserRegisterController> {
  const UserRegisterView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.all(6),
                  child: Column(
                      children: [
                        const SizedBox(height: 84),
                        const Text(
                          'Register',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 30,
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                              children: [
                                TextField(
                                    controller: controller.emailController,
                                    focusNode: controller.focusEmail,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      labelText: "Email",
                                      border: const OutlineInputBorder(),
                                    ),

                                    onSubmitted: (str) => controller.focusPassword.requestFocus()
                                ),

                                SizedBox(height: 20),

                                Obx(() {
                                  return TextField(
                                      controller: controller.passwordController,
                                      obscureText: controller.obscurePassword.value,
                                      focusNode: controller.focusPassword,
                                      textInputAction: TextInputAction.next,
                                      autofocus: false,
                                      onSubmitted: (str) => controller.focusConfirmPassword.requestFocus(),
                                      decoration: InputDecoration(
                                        labelText: "Password",
                                        border: const OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            controller.obscurePassword.value
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed: () => controller.obscurePassword.toggle(),
                                        ),

                                      )
                                  );
                                }),

                                SizedBox(height: 20),

                                Obx(() {
                                  return TextField(
                                      controller: controller.confirmPasswordController,
                                      obscureText: controller.obscureConfirmPassword.value,
                                      focusNode: controller.focusConfirmPassword,
                                      textInputAction: TextInputAction.done,
                                      autofocus: false,
                                      onSubmitted: (str) => controller.onTapRegister(context),
                                      decoration: InputDecoration(
                                        labelText: "Confirm Password",
                                        border: const OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            controller.obscureConfirmPassword.value
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed: () => controller.obscureConfirmPassword.toggle(),
                                        ),
                                      )
                                  );
                                }),
                              ]
                          ),
                        ),

                      ]
                  )
              ),
            ),
          ),
          // button login
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, top: 0, bottom: 8),
            child: ElevatedButton(
              onPressed: () => controller.onTapRegister(context),
              style: const ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(Colors.white),
                backgroundColor: WidgetStatePropertyAll(Colors.blue),
                minimumSize: WidgetStatePropertyAll(Size(double.infinity, 50)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                )),
              ),
              child: const Text('Register'),
            ),
          ),
        ],
      ),
    );
  }
}
