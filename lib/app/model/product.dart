import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../util/timestamp_converter.dart';

part 'product.freezed.dart';
part 'product.g.dart';

const String kProductId = 'id';
const String kProductName = 'name';
const String kCategoryId = 'category_id';
const String kProductPrice = 'price';
const String kProductImageUrl = 'image_url';
const String kProductStock = 'stock';
const String kCreatedAt = 'created_at';

@freezed
abstract class Product with _$Product {

  const factory Product({
    @JsonKey(name: kProductId) @Default('') String id,
    @JsonKey(name: kProductName) @Default('') String name,
    @JsonKey(name: kCategoryId) @Default('') String categoryId,
    @JsonKey(name: kProductPrice) @Default(0.0) double price,
    @JsonKey(name: kProductImageUrl) @Default('') String imageUrl,
    @JsonKey(name: kProductStock) @Default(0) int stock,
    @JsonKey(name: kCreatedAt) @TimestampConverter() Timestamp? createdAt,
  }) = _Product;

  factory Product.fromJson(Map<String, Object?> json) =>
      _$ProductFromJson(json);
}
