import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/controllers/theme_controller.dart';
import 'package:get/get.dart';

import 'app/controllers/titlebar_controller.dart';
import 'app/modules/base/route_observer.dart';
import 'app/modules/common/title_bar.dart';
import 'app/network/firestore_service.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // rules_version = '2';
  // service cloud.firestore {
  //   match /databases/{database}/documents {
  //
  //     match /apps/pos_system/users/{uid} {
  //       allow read, write: if request.auth != null
  // && request.auth.uid == uid;
  // }
  //
  // match /apps/pos_system/stores/{storeId} {
  // allow read: if isStoreMember(storeId);
  // allow write: if isStoreOwner(storeId);
  // }
  //
  // match /apps/pos_system/stores/{storeId}/members/{uid} {
  // allow read: if request.auth.uid == uid;
  // allow write: if isStoreOwner(storeId);
  // }
  // }
  // }

  // Initialize Firestore Service
  await Get.putAsync(() => FirestoreService().init());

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
      defaultTransition: Transition.cupertino, //Transition.cupertino,
      transitionDuration: Duration(milliseconds: 300),
      builder: (context, child) {
        final titleBarController = Get.find<TitleBarController>();
        final themeController = Get.find<ThemeController>();

        return Obx(() =>
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: themeController.systemUiStyle.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                color: themeController.safeAreaColor.value,
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: Column(
                    children: [

                      // Hide TitleBar if showTitleBar is true
                      if (titleBarController.isShowTitleBar.value)
                        TitleBar(
                          title: titleBarController.title.value, // Static title
                          showBackButton: titleBarController.showBackButton.value,
                          showXButton: titleBarController.showXButton.value,
                          centerTitle: titleBarController.centerTitle.value,
                          backgroundColor: titleBarController.backgroundColor.value,
                          onBackPressed: titleBarController.onBackPressed.value,
                          titleOptions: titleBarController.titleOptions.value,
                        ),

                      // All pages render below the TitleBar
                      Expanded(
                        child: child ?? SizedBox(),
                      ),
                    ],
                  ),
                  bottomNavigationBar: GetPlatform.isIOS
                      ? null
                      : SafeArea(
                    top: false,
                    child: const SizedBox.shrink(),
                  ),

                ),
              ),
            )
        );
      }
    );
  }
}
