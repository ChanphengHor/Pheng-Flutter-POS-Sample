import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../util/timestamp_converter.dart';

part 'shop_model.freezed.dart';
part 'shop_model.g.dart';

///if you are using freezed version 3.0.0 or above you have to add abstract or sealed modifier as in the migration guide it is stated that
@freezed
abstract class ShopModel with _$ShopModel {
  const factory ShopModel({
    @JsonKey(name: 'shop_id')
    required String shopId,

    @JsonKey(name: 'shop_name')
    required String shopName,

    @JsonKey(name: 'shop_icon')
    @Default('') String shopIcon,

    @JsonKey(name: 'shop_desc')
    @Default('') String shopDesc,

    @JsonKey(name: 'is_enabled')
    @Default(true) bool isEnabled,

    @JsonKey(name: 'created_at')
    @TimestampConverter()
    Timestamp? createdAt,

    @JsonKey(name: 'updated_at')
    @TimestampConverter()
    Timestamp? updatedAt,

    @JsonKey(name: 'index')
    @Default(0) int index,
  }) = _ShopModel;

  factory ShopModel.fromJson(Map<String, dynamic> json) =>
      _$ShopModelFromJson(json);
}

