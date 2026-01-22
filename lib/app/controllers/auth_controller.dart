import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../util/dev_log.dart';
import '../../util/shared_pref.dart';
import '../../util/utils.dart';
import '../core/const/app_const.dart';
import '../core/di/controller_locator.dart';
import '../core/di/repository_locator.dart';
import '../model/user_model.dart';
import '../routes/app_pages.dart';

class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;

  final Rxn<User?> user = Rxn<User>();
  StreamSubscription<User?>? _sub;
  final authReady = false.obs;


  @override
  void onInit() {
    super.onInit();

    // Listen: this will fire after Firebase restores the previous session
    _sub = _auth.authStateChanges().listen((u) {
      user.value = u;
      authReady.value = true; // set it
    }, onError: (e) {
      user.value = null;
      authReady.value = true; // set it even on error
    });

  }

  Future<void> onLoginRoute(User? user) async {
    if (user != null) {
      if (user.uid.isNotEmpty) {
        final UserModel userModel = await RepositoryLocator.userRepo.getById(user.uid) ?? UserModel();
        DevLog.eWithTag("Login User Info", userModel.toString());
        ControllerLocator.userController.setUserInfo(userModel);
      }

      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  Future<void> onLoginByEmailPassword(
      String usernameEmail,
      String password,
      bool isAutoLogin, {
        void Function(bool)? onLoading,
        VoidCallback? onEmailEmpty,
        VoidCallback? onPasswordEmpty,
        required void Function(User? user)? onLoginSuccess,
        void Function(User? user)? onOfflineLoginSuccess,
        void Function(String message)? onLoginError,
      }) async {
    final usernameEmailTrim = usernameEmail.trim();
    final passwordTrim = password;

    if (usernameEmailTrim.isEmpty) {
      onEmailEmpty?.call();
      return;
    }
    if (passwordTrim.isEmpty) {
      onPasswordEmpty?.call();
      return;
    }

    try {
      onLoading?.call(true);

      final isEmail = GetUtils.isEmail(usernameEmailTrim);
      var verifiedEmail = "";

      /// is Email detected
      if (isEmail) {
        verifiedEmail = usernameEmailTrim;
      }
      /// is username detected
      else {
        final user = await RepositoryLocator.userRepo.findUserBy(UserModel.kUsername, usernameEmailTrim);
        DevLog.eWithTag("Fetched UserInfo", user.toString());
        if (user == null) {
          onLoginError?.call('Login failed. User not found!');
          return;
        } else {
          verifiedEmail = user.email;
        }
      }

      final hasNet = await Utils.hasInternet();

      // ---- OFFLINE: only allow if Firebase already has a session ----
      if (!hasNet) {
        if (user.value != null) {
          final emailDB = user.value?.email??'';
          if (verifiedEmail == emailDB) {
            await SharedPref.setBool(AppConst.keyAutoLogin, isAutoLogin);
            onOfflineLoginSuccess?.call(user.value);
          } else {
            onLoginError?.call("Login failed. An internet connection is required for the first login.");
          }
        } else {
          onLoginError?.call("Login failed. An internet connection is required for the first login.");
        }
        return;
      }

      // ---- ONLINE: real sign-in ----
      else {

        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: verifiedEmail,
          password: passwordTrim,
        );

        user.value = cred.user;
        if (user.value == null) {
          onLoginError?.call('Login failed. Please try again.');
          return;
        }

        await SharedPref.setBool(AppConst.keyAutoLogin, isAutoLogin);
        onLoginSuccess?.call(user.value);
      }

    } on FirebaseAuthException catch (ex) {
      ex.printError();
      onLoginError?.call(_friendlyAuthError(ex));
    } catch (_) {
      onLoginError?.call('Login failed. Please try again.');
    } finally {
      onLoading?.call(false);
    }
  }

  String _friendlyAuthError(FirebaseAuthException ex) {
    switch (ex.code) {
      case 'invalid-email':
        return 'Invalid email format.';
      case 'user-not-found':
        return 'No account found for that email.';
      case 'wrong-password':
        return 'Wrong password.';
      case 'user-disabled':
        return 'This account is disabled.';
      case 'network-request-failed':
        return 'No internet connection. First login requires internet.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'invalid-credential':
        return 'Login failed, please check your email and password.';
      default:
        return ex.message ?? 'Login failed.';
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  // Optional helpers
  Future<void> signOut() => _auth.signOut();
}
