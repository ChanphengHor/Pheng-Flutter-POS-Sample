import 'package:get/get.dart';
import 'package:flutter_pos_sample/app/entities/product.dart';

class CartController extends GetxController {
  final RxList<Product> cartItems = <Product>[].obs;
  
  void addToCart(Product product) {
    cartItems.add(product);
  }
  
  int get itemCount => cartItems.length;
  
  void clearCart() {
    cartItems.clear();
  }
}
