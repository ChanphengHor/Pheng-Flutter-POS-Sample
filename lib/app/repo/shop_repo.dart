import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_pos_sample/app/model/shop_model.dart';
import 'package:flutter_pos_sample/app/repo/base_repo.dart';

class ShopRepo extends BaseRepo<ShopModel>{
  @override
  String get collectionName => "shops";

  @override
  ShopModel fromFirestore(DocumentSnapshot doc) {
    final data = convertDocumentSnap(doc);

    // inject docId if you store it in the model
    data['ShopModel.kShopId'] ??= doc.id;

    return ShopModel.fromJson(data);
  }

  @override
  Map<String, dynamic> toFirestore(ShopModel model) {
    return {
      ...model.toJson(),

      // normalize (optional)
      // Example
      // final a = [1, 2, 3];
      // final b = [...a, 4, 5];
      // b = [1, 2, 3, 4, 5]
      // ShopModel.kShopName: model.shopName.trim(),
      //
      // // timestamps (best in repo, not model)
      // ShopModel.kCreatedAt: FieldValue.serverTimestamp(),
      // ShopModel.kUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

}