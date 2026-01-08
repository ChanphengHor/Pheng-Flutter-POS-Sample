import 'dart:async';
import 'package:get/get.dart';
import '../model/user_model.dart';

class UserController extends GetxController {
  final Rx<UserModel> _userInfo = Rx<UserModel>(UserModel());
  UserModel get userInfo => _userInfo.value;

  bool get isLoggedIn => _userInfo.value.uid.isNotEmpty;

  void setUserInfo(UserModel user) {
    _userInfo.value = user;
  }

  void logout() {
    _userInfo.value = UserModel();
  }

  @override
  Future<void> onInit() async {
    super.onInit();
  }
}
