import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

part 'shop_owner_model.freezed.dart';

part 'shop_owner_model.g.dart';

@freezed
abstract class ShopOwnerModel with _$ShopOwnerModel {
  const factory ShopOwnerModel({
    @Default('') String shopId,
    @Default('') String shopName,
    @Default(<String>[]) List<String> shopOwnerUIds,
  }) = _ShopOwnerModel;

  factory ShopOwnerModel.fromJson(Map<String, Object?> json) => _$ShopOwnerModelFromJson(json);
}