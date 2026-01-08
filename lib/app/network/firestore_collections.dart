

abstract class FirestoreCollections {
  static const String collectionRoot        = "apps";
  static const String collectionApp         = "pos_system";
  static const String collectionUsers       = "$collectionRoot/$collectionApp/users";
  static const String collectionShopList    = "$collectionRoot/$collectionApp/shop_list";
  static const String collectionShopOwner   = "$collectionRoot/$collectionApp/shop_owner";
}