import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseFirestore get firestore => _firestore;

  // Initialize service
  Future<FirestoreService> init() async {
    // Optional: Enable offline persistence
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    return this;
  }

  // Generic CRUD operations

  // Create/Add document
  Future<DocumentReference<Map<String, dynamic>>> addDocument(
      String collection,
      Map<String, dynamic> data,
      ) {
    return _firestore.collection(collection).add(data);
  }

  // Set document with ID
  Future<void> setDocument(
      String collection,
      String docId,
      Map<String, dynamic> data, {
        bool merge = false,
      }) {
    return _firestore
        .collection(collection)
        .doc(docId)
        .set(data, SetOptions(merge: merge));
  }

  // Update document
  Future<void> updateDocument(
      String collection,
      String docId,
      Map<String, dynamic> data,
      ) {
    return _firestore.collection(collection).doc(docId).update(data);
  }

  // Delete document
  Future<void> deleteDocument(String collection, String docId) {
    return _firestore.collection(collection).doc(docId).delete();
  }

  // Get single document
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
      String collection,
      String docId,
      ) {
    return _firestore.collection(collection).doc(docId).get();
  }

  // Get collection
  // Get collection with multiple options
  Future<QuerySnapshot> getCollection(
      String collectionName, {
        String? orderBy,
        bool descending = false,
        int? limit,
        Map<String, dynamic>? where,
      }) async {
    Query query = firestore.collection(collectionName);

    // Add where conditions
    if (where != null) {
      where.forEach((field, value) {
        query = query.where(field, isEqualTo: value);
      });
    }

    // Add ordering
    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    // Add limit
    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.get();
  }

  // Get collection with query
  Future<QuerySnapshot<Map<String, dynamic>>> getCollectionWhere(
  String collection, {
  required String field,
  required dynamic value,
  QueryCondition queryCondition = QueryCondition.isEqualTo,
  int? limit,
  String? orderBy,
  bool descending = false,
}) async {
  Query<Map<String, dynamic>> query = _firestore.collection(collection);

  switch (queryCondition) {
    case QueryCondition.isEqualTo:
      query = query.where(field, isEqualTo: value);
      break;
    case QueryCondition.arrayContains:
      query = query.where(field, arrayContains: value);
      break;
    case QueryCondition.arrayContainsAny:
      query = query.where(field, arrayContainsAny: value as List);
      break;
    case QueryCondition.whereIn:
      query = query.where(field, whereIn: value as List);
      break;
    case QueryCondition.isNull:
      query = query.where(field, isNull: true);
      break;
  }

  if (orderBy != null) {
    query = query.orderBy(orderBy, descending: descending);
  }

  if (limit != null) {
    query = query.limit(limit);
  }

  try {
    return await query.get();
  } on FirebaseException catch (e) {
    if (e.code == 'failed-precondition') {
      throw FirebaseException(
        plugin: e.plugin,
        code: e.code,
        message:
            'Missing Firestore composite index.\n'
            'Collection: $collection\n'
            'Where: $field ($queryCondition) = $value\n'
            'OrderBy: $orderBy, descending: $descending\n'
            'Fix: Create the required composite index in Firebase Console.',
      );
    }
    rethrow;
  }
}


  // Stream single document
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamDocument(
      String collection,
      String docId,
      ) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  // Stream collection
  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(
      String collection,
      ) {
    return _firestore.collection(collection).snapshots();
  }

  // Stream collection with query
  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollectionWhere(
      String collection, {
        required String field,
        required dynamic value,
        int? limit,
        String? orderBy,
        bool descending = false,
      }) {
    Query<Map<String, dynamic>> query =
    _firestore.collection(collection).where(field, isEqualTo: value);

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots();
  }

  // Batch operations
  Future<void> batchWrite(
      List<Map<String, dynamic>> operations,
      ) async {
    final batch = _firestore.batch();

    for (final operation in operations) {
      final docRef = _firestore
          .collection(operation['collection'] as String)
          .doc(operation['docId'] as String);

      final type = operation['type'] as String;

      if (type == 'set') {
        batch.set(docRef, operation['data'] as Map<String, dynamic>);
      } else if (type == 'update') {
        batch.update(docRef, operation['data'] as Map<String, dynamic>);
      } else if (type == 'delete') {
        batch.delete(docRef);
      }
    }

    await batch.commit();
  }
}

enum QueryCondition {
  isEqualTo,
  arrayContains,
  arrayContainsAny,
  whereIn,
  isNull,
}
