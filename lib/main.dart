import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/controllers/titlebar_controller.dart';
import 'app/modules/base/route_observer.dart';
import 'app/modules/common/title_bar.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // optional
      statusBarIconBrightness: Brightness.light, // ANDROID (white icons)
      statusBarBrightness: Brightness.dark, // IOS (white icons)
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      initialRoute: AppPages.INITIAL,
      initialBinding: AppPages.INITIAL_BINDING,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino, // Smooth transition
      transitionDuration: Duration(milliseconds: 300),
      builder: (context, child) {
        final titleBarController = Get.find<TitleBarController>();

        return Scaffold(
          body: Column(
            children: [
              // Single persistent TitleBar
              Obx(() {
                  // Hide TitleBar if showTitleBar is false
                if (!titleBarController.isShowTitleBar.value) {
                  return SizedBox.shrink(); // Returns empty widget
                }

                return TitleBar(
                  title: titleBarController.title.value, // Static title
                  showBackButton: titleBarController.showBackButton.value,
                  showXButton: titleBarController.showXButton.value,
                  centerTitle: titleBarController.centerTitle.value,
                  onBackPressed: titleBarController.onBackPressed.value,
                  actions: titleBarController.actions.value,
                );
              }),

              // All pages render below the TitleBar
              Expanded(
                child: child ?? SizedBox(),
              ),
            ],
          ),
        );
      }
    );
  }
}
