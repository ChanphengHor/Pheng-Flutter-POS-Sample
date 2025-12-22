import 'package:flutter_pos_sample/util/com_loading.dart';
import 'package:get/get.dart';

class BaseController extends GetxController {
  final isLoading = false.obs;

  void showLoading() => isLoading.value = true;
  void hideLoading() => isLoading.value = false;

}