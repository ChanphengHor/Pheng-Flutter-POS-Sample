import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import 'login_controller.dart';

class LoginView extends BaseView<LoginController> {
  const LoginView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
              children: [
                // My Custom AppBar View Title
                Container(
                  width: double.infinity,
                  height: 50,
                  color: Colors.blue,
                  alignment: Alignment.center,
                  child: const Text("Title"),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.all(6),
                        child: Column(
                            children: [
                              const SizedBox(height: 50.00),
                              const Text(
                                'Login Screen',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 30,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.only(top: 80, bottom: 50, left: 24, right: 24),
                                child: Column(
                                    children: [
                                      TextField(
                                        controller: controller.usernameController,
                                        focusNode: controller.focusUsername,
                                        decoration: const InputDecoration(
                                          labelText: "Username",
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 14.00),
                                      Obx(() {
                                        return TextField(
                                            controller: controller.passwordController,
                                            obscureText: controller.obscurePassword.value,
                                            focusNode: controller.focusPassword,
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

                                      const SizedBox(height: 14.00),

                                      Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            InkWell(
                                              onTap: () => controller.autoLogin.toggle(),
                                              borderRadius: BorderRadius.circular(8),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      children: [
                                                        Obx(() => Checkbox(
                                                          value: controller.autoLogin.value,
                                                          onChanged: (v) => controller.autoLogin.toggle(),
                                                          splashRadius: 0,

                                                          // remove checkbox padding
                                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                          visualDensity: const VisualDensity(
                                                            horizontal: -4,
                                                            vertical: -4,
                                                          )
                                                        )),
                                                        const SizedBox(width: 8),
                                                        const Text('Auto Login'),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            InkWell(
                                              onTap: () {
                                                Get.toNamed(Routes.USER_REGISTER);
                                              },
                                              // make the ripple animation radius
                                              borderRadius: BorderRadius.circular(8),
                                              child:  Padding(
                                                padding: const EdgeInsets.all(8),
                                                child: const Text('Register'),
                                              ),
                                            )
                                          ]
                                      )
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
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      controller.onTapLogin(context);
                    },
                    style: const ButtonStyle(
                      foregroundColor: WidgetStatePropertyAll(Colors.white),
                      backgroundColor: WidgetStatePropertyAll(Colors.blue),
                      minimumSize: WidgetStatePropertyAll(Size(double.infinity, 50)),
                      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      )),
                    ),
                    child: const Text('Login'),
                  ),
                ),
              ]
          ),
        ),
      ),
    );
  }
}

@Preview(
    name: 'Login Screen',
    brightness: Brightness.light
)
Widget loginViewPreview() {
  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (_) {
        // ✅ safe in preview: avoid "already registered" error
        if (!Get.isRegistered<LoginController>()) {
          Get.put(LoginController());
        }
        return const LoginView();
      },
    ),
  );
}
