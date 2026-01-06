// lib/app/data/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  // Field keys
  static const String kUid = 'uid';
  static const String kUsername = 'username';
  static const String kEmail = 'email';
  static const String kIsEnabled = 'isEnabled';
  static const String kCreatedAt = 'createdAt';
  static const String kUpdatedAt = 'updatedAt';

  final String uid;
  final String username;
  final String email;
  final bool isEnabled;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const UserModel({
    this.uid = '',
    this.username = '',
    this.email = '',
    this.isEnabled = false,
    this.createdAt,
    this.updatedAt,
  });

  // Normalized values
  String get emailNormalized => email.toLowerCase().trim();
  String get usernameNormalized => username.trim();

  UserModel copyWith({
    String? uid,
    String? username,
    String? email,
    bool? isEnabled,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      email: email ?? this.email,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 🔥 Used by Firestore `.set(user)`
  Map<String, Object?> toFirestore() {
    return {
      kUid: uid,
      kUsername: usernameNormalized,
      kEmail: emailNormalized,
      kIsEnabled: isEnabled,
      kCreatedAt: FieldValue.serverTimestamp(),
      kUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  /// 🔥 Used by Firestore `.update(...)`
  Map<String, Object?> toUpdateMap() {
    return {
      kUsername: usernameNormalized,
      kEmail: emailNormalized,
      kIsEnabled: isEnabled,
      kUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  /// 🔥 Used by Firestore `.get()`
  factory UserModel.fromFirestore(DocumentSnapshot doc,) {
    final data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      throw StateError('User doc ${doc.id} has no data');
    }

    return UserModel(
      uid: (data[kUid] as String?) ?? doc.id,
      username: (data[kUsername] as String?) ?? '',
      email: (data[kEmail] as String?) ?? '',
      isEnabled: (data[kIsEnabled] as bool?) ?? false,
      createdAt: data[kCreatedAt] as Timestamp?,
      updatedAt: data[kUpdatedAt] as Timestamp?,
    );
  }

  @override
  String toString() {
    return 'UserModel{uid: $uid, username: $username, email: $email, isEnabled: $isEnabled, createdAt: $createdAt, updatedAt: $updatedAt}';
  }


}
