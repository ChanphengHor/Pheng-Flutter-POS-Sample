// lib/app/data/repositories/user_repo.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_pos_sample/app/network/firestore_collections.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';

import '../model/user_model.dart';
import 'base_repo.dart';

class UserRepo extends BaseRepo<UserModel> {
  @override
  String get collectionName => FirestoreCollections.collectionUsers;

  @override
  UserModel fromFirestore(DocumentSnapshot doc) {
    final data = convertDocumentSnap(doc);
    // inject docId if you store it in the model
    data[UserModel.kUid] ??= doc.id;
    return UserModel.fromJson(data);
  }

  @override
  Map<String, dynamic> toFirestore(UserModel model) {
    return model.toJson();
  }

  // Base CRUD methods are inherited from BaseRepo
  // You can use: create, getById, getAll, update, delete, etc.

  // Add custom methods specific to User
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final users = await getWhere(field: 'email', value: email);
      if (users != null) {
        return users.isNotEmpty ? users.first : null;
      }
    } catch (e) {
      DevLog.e('Failed to get user by email: $e');
    }
    return null;
  }

  Future<bool> userExistsByEmail(String email) async {
    try {
      final users = await getWhere(field: 'email', value: email);
      return users != null && users.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Stream<UserModel?> streamUserByEmail(String email) {
    return streamWhere(field: 'email', value: email).map(
          (users) => users.isNotEmpty ? users.first : null,
    );
  }

  // Custom query methods
  Future<List<UserModel>?> getActiveUsers() async {
    try {
      return await getWhere(field: 'isActive', value: true);
    } catch (e) {
      DevLog.e('Failed to get active users: $e');
    }
    return null;
  }

  Future<List<UserModel>?> getUsersByRole(String role) async {
    try {
      return await getWhere(field: 'role', value: role);
    } catch (e) {
      DevLog.e('Failed to get users by role: $e');
    }
    return null;
  }

  /// SELECT * FROM users
  /// WHERE username == "john"
  /// LIMIT 1
  /// /apps/pos_system/users/{uid}
  ///   └── username: "john"
  ///
  ///
  ///   rules_version = '2';
  // service cloud.firestore {
  //   match /databases/{database}/documents {
  //
  //     match /apps/pos_system/users/{uid} {
  //       allow create, update: if request.auth != null
  //         && request.auth.uid == uid
  //         && isLowercaseUsername();
  //
  //       allow read: if request.auth != null;
  //     }
  //   }
  // }
  //
  // function isLowercaseUsername() {
  //   // username must exist
  //   return request.resource.data.username is string
  //     // must equal its lowercase version
  //     && request.resource.data.username ==
  //        request.resource.data.username.toLowerCase();
  // }
  ///
  Future<bool> findUserByUsername(String username) async {
    final user = await findUserBy(UserModel.kUsername, username, caseSensitive: false);
    return user != null;
  }

  Future<UserModel?> findUserBy(String field, String value, {bool caseSensitive = true}) async {
    final user = await getFirstWhere(
      field: field,
      value: (!caseSensitive) ? value.trim() : value.trim().toLowerCase(),
    );

    return user;
  }
}