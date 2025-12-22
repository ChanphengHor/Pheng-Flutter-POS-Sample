import 'package:flutter_pos_sample/conf/app_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../services/auth_service.dart';


// // login
// ref.read(userProvider.notifier).state = user;
// Get.offAllNamed('/home');
//
// // logout
// ref.read(userProvider.notifier).state = null;
// Get.offAllNamed('/login');

final appManagerProvider = StateProvider<AppManager?>((ref) => null);
final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref));
