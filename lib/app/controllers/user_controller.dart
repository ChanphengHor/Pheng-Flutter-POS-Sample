import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;
import 'package:flutter_pos_sample/app/const/app_const.dart';
import 'package:flutter_pos_sample/util/shared_pref.dart';
import 'package:get/get.dart';

import '../../extension/extension.dart';
import '../../util/dev_log.dart';
import '../../util/utils.dart';
import '../model/user_model.dart';
import '../network/repository.dart';

class UserController extends GetxController {
  final Rxn<User> user = Rxn<User>();
  StreamSubscription<User?>? _sub;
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
    DevLog.e("UserController onInit");
    //user.bindStream(FirebaseAuth.instance.authStateChanges());
    _sub = FirebaseAuth.instance.authStateChanges().listen((u) {
      DevLog.e("authStateChanges emit: ${u?.uid}");
      user.value = u;
    },
      onError: (e) {
        DevLog.e("authStateChanges error: $e");
      }
    );
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  /// Login with email and password
  Future<void> onLoginByEmailPassword(
      String usernameEmail,
      String password,
      bool isAutoLogin, {
        void Function(bool)? onLoading,
        VoidCallback? onEmailEmpty,
        VoidCallback? onPasswordEmpty,
        required void Function(UserModel user)? onLoginSuccess,
        void Function(UserModel user)? onOfflineLoginSuccess,
        void Function(String message)? onLoginError,
      }) async {
    final e = usernameEmail.trim();
    final p = password;

    if (e.isEmpty) {
      onEmailEmpty?.call();
      return;
    }
    if (p.isEmpty) {
      onPasswordEmpty?.call();
      return;
    }

    onLoading?.call(true);

    try {
      final hasNet = await Utils.hasInternet();

      // ---- OFFLINE: only allow if Firebase already has a session ----
      if (!hasNet) {
        if (!isAutoLogin) {
          onLoginError?.call('No internet. Auto-login is off.');
          return;
        }

        final u = FirebaseAuth.instance.currentUser;
        if (u == null) {
          onLoginError?.call('No internet connection. First login requires internet.');
          return;
        }

        final user = UserModel(
          uid : u.uid.toSafeString(),
          email: (u.email ?? e).toSafeString(),
        );

        final savedEmail = await SharedPref.getString(AppConst.keyEmail);

        if (savedEmail != e) {
          onLoginError?.call('Email mismatch. Please login again.');
          return;
        }

        setUserInfo(user);
        onOfflineLoginSuccess?.call(user);
        return;
      }

      // ---- ONLINE: real sign-in ----
      else {

        final isEmail = GetUtils.isEmail(e);
        var loginEmail = e;

        if (!isEmail) {
          final user = await Repository.userRepo.findUserBy(UserModel.kUsername, e);
          DevLog.eWithTag("User Info", user.toString());
          if (user == null) {
            onLoginError?.call('Login failed. User not found!');
            return;
          } else {
            loginEmail = user.email;
          }
        }

        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: loginEmail,
          password: p,
        );

        final u = cred.user;
        if (u == null) {
          onLoginError?.call('Login failed. Please try again.');
          return;
        }

        final user = UserModel(
          uid : u.uid.toSafeString(),
          email: (u.email ?? e).toSafeString(),
        );

        setUserInfo(user);

        // Save only safe info
        await SharedPref.setString(AppConst.keyEmail, e);
        await SharedPref.setString(AppConst.keyUUID, user.uid);
        await SharedPref.setBool(AppConst.keyAutoLogin, isAutoLogin);

        onLoginSuccess?.call(user);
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

}