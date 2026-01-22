import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../util/timestamp_converter.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  // Field keys
  static const String kUid = 'uid';
  static const String kUsername = 'username';
  static const String kEmail = 'email';
  static const String kIsEnabled = 'isEnabled';
  static const String kCreatedAt = 'createdAt';
  static const String kUpdatedAt = 'updatedAt';

  const factory UserModel({
    @Default('') String uid,
    @Default('') String username,
    @Default('') String email,
    @Default(false) bool isEnabled,
    @TimestampConverter() Timestamp? createdAt,
    @TimestampConverter() Timestamp? updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}
