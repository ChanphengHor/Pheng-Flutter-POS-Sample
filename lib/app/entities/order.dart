import 'package:flutter_pos_sample/app/entities/product.dart';

class Order {
  final String userId;
  final List<Product> items;
  final String language;

  Order({required this.userId, required this.items, required this.language});
}