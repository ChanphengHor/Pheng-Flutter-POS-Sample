import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../conf/app_manager.dart';
import '../providers/app_manager_provider.dart';

class AuthService {
  AuthService(this.ref);
  final Ref ref;

  Future<bool> loginWithEmail(String email, String password) async {
    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final u = cred.user;
    if (u == null) return false;

    // ✅ set session in one place
    ref.read(appManagerProvider.notifier).state = AppManager(true, User(u.uid, u.email??'ss', u.displayName??'ss'));
    return true;
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    ref.read(appManagerProvider.notifier).state = null;
  }
}