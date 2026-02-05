import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_pos_sample/app/model/shop_owner_model.dart';
import 'package:flutter_pos_sample/app/network/firestore_collections.dart';
import 'package:flutter_pos_sample/app/repo/base_repo.dart';

import '../../util/dev_log.dart';

class ShopOwnerRepo extends BaseRepo<ShopOwnerModel> {
  @override
  String get collectionName => FirestoreCollections.collectionShopOwner;

  @override
  ShopOwnerModel fromFirestore(DocumentSnapshot<Object?> doc) {
    final data = convertDocumentSnap(doc);
    return ShopOwnerModel.fromJson({
      ...data,
      'shop_id': doc.id,
    });
  }

  @override
  Map<String, dynamic> toFirestore(ShopOwnerModel model) {
    final json = model.toJson();
    DevLog.dWithTag('toFirestore', json.toString());

    // Convert ShopOwnerInfo objects to maps

    return json;
  }



}