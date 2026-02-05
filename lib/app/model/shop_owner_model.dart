import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../util/timestamp_converter.dart';

part 'shop_owner_model.freezed.dart';
part 'shop_owner_model.g.dart';

@freezed
abstract class ShopOwnerModel with _$ShopOwnerModel {
  // Field keys
  static const String kShopOwnerModel = 'SHOP_OWNER_MODEL';
  static const String kSelectedShopId = 'SELECTED_SHOP_ID';
  static const String kShopId = 'shop_id';
  static const String kShopName = 'shop_name';
  static const String kShopIcon = 'shop_icon';
  static const String kOwnerRoles = 'owner_roles';
  static const String kOwnerUids = 'owner_uids';
  static const String kIsDeleted = 'is_deleted';
  static const String kCreatedAt = 'created_at';

  @JsonSerializable(explicitToJson: true)
  const factory ShopOwnerModel({
    @JsonKey(name: 'shop_id')
    @Default('') String shopId,

    @JsonKey(name: 'shop_name')
    @Default('') String shopName,

    @JsonKey(name: 'shop_icon')
    @Default('') String shopIcon,

    @JsonKey(name: 'owner_roles')
    @Default(<ShopOwnerRole>[]) List<ShopOwnerRole> ownerRoles,

    @JsonKey(name: 'owner_uids')
    @Default(<String>[]) List<String> ownerUids,

    @JsonKey(name: 'is_deleted')
    @Default(false) bool isDeleted,

    @JsonKey(name: 'created_at')
    @TimestampConverter()
    Timestamp? createdAt,

    // UI-only field (won't be saved to Firestore)
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(false)
    bool isSelected,
  }) = _ShopOwnerModel;

  factory ShopOwnerModel.fromJson(Map<String, dynamic> json) => _$ShopOwnerModelFromJson(json);
}

@freezed
abstract class ShopOwnerRole with _$ShopOwnerRole {
  const factory ShopOwnerRole({
    @JsonKey(name: 'owner_uid') @Default('') String ownerUid,
    @JsonKey(name: 'owner_role') @Default('') String ownerRole,
  }) = _ShopOwnerRole;

  factory ShopOwnerRole.fromJson(Map<String, dynamic> json) =>
      _$ShopOwnerRoleFromJson(json);
}