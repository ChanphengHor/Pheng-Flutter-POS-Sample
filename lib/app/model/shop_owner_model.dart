import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../util/timestamp_converter.dart';

part 'shop_owner_model.freezed.dart';
part 'shop_owner_model.g.dart';

@freezed
abstract class ShopOwnerModel with _$ShopOwnerModel {
  const factory ShopOwnerModel({
    @JsonKey(name: 'shop_id')
    @Default('') String shopId,

    @JsonKey(name: 'shop_name')
    @Default('') String shopName,

    @JsonKey(name: 'shop_icon')
    @Default('') String shopIcon,

    @JsonKey(name: 'shop_owner_uids')
    @Default(<String>[]) List<String> shopOwnerUIds,

    @JsonKey(name: 'is_delected')
    @Default(false) bool isDeleted,

    @JsonKey(name: 'created_at')
    @TimestampConverter()
    Timestamp? createdAt,
  }) = _ShopOwnerModel;

  factory ShopOwnerModel.fromJson(Map<String, Object?> json) => _$ShopOwnerModelFromJson(json);
}