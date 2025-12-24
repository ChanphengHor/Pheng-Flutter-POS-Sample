import 'package:get/get.dart';

class SettingController extends GetxController {
  final RxBool isDarkMode = false.obs;
  final RxString language = 'en'.obs;

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }

  void changeLanguage(String lang) {
    language.value = lang;
  }
}