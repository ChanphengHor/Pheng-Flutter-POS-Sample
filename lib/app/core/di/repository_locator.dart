import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';

import '../../repo/user_repo.dart';

class RepositoryLocator {
  static UserRepo get userRepo => Get.find<UserRepo>();
}