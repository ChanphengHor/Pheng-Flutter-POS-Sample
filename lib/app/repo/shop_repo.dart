import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_pos_sample/app/model/shop_model.dart';
import 'package:flutter_pos_sample/app/repo/base_repo.dart';

import '../network/firestore_collections.dart';

class ShopRepo extends BaseRepo<ShopModel>{
  @override
  String get collectionName => FirestoreCollections.collectionShopList;

  @override
  ShopModel fromFirestore(DocumentSnapshot doc) {
    final data = convertDocumentSnap(doc);

    // inject docId if you store it in the model
    //data['ShopModel.kShopId'] ??= doc.id;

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

  Future<int> getLatestIndex() async {
    final snapshot = await FirebaseFirestore.instance
        .collection(collectionName)
        .orderBy('index', descending: true) // Highest first
        .limit(1) // Only get the top one
        .get();

    if (snapshot.docs.isEmpty) {
      return 0; // No shops yet
    }

    final data = snapshot.docs.first.data();
    return data['index'] as int;
  }

}