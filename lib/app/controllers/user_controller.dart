import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../entities/user.dart';

class UserController extends GetxController {
  final Rx<User> _user = Rx<User>(User());

  User get user => _user.value;
  bool get isLoggedIn => _user.value.id.isNotEmpty;

  void setUser(User user) {
    _user.value = user;
  }

  void logout() {
    _user.value = User();
  }
}