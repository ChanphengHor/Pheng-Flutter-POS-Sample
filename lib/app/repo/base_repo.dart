// lib/app/data/repositories/base_repo.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';
import '../network/firestore_service.dart';
import 'package:get/get.dart';

abstract class BaseRepo<T> {
  final FirestoreService firestoreService = Get.find<FirestoreService>();

  // Abstract properties - must be implemented by child classes
  String get collectionName;

  // Abstract methods - must be implemented by child classes
  T fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore(T model);

  Map<String, dynamic> convertDocumentSnap(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw StateError('Shop doc ${doc.id} has no data');
    }
    return data;
  }

  String newDocId() {
    return FirebaseFirestore.instance.collection(collectionName).doc().id;
  }

  // Create
  Future<String> create(T model) async {
    try {
      final docRef = await firestoreService.addDocument(
        collectionName,
        toFirestore(model),
      );
      return docRef.id;
    } catch (e) {
      //throw Exception('Failed to create document: $e');
      DevLog.eWithTag("BaseRepo", "Failed to create document: $e");
      return "";
    }
  }

  Future<List<String>> createBatch(List<T> models) async {
    final List<String> docIds = [];

    try {
      for (var model in models) {
        final docRef = await firestoreService.addDocument(
          collectionName,
          toFirestore(model),
        );
        docIds.add(docRef.id);
      }
      return docIds;
    } catch (e) {
      DevLog.eWithTag("BaseRepo", "Failed to create documents: $e");
      return docIds; // Returns successfully created IDs
    }
  }

  // Create with custom ID
  Future<bool> createWithId(String id, T model) async {
    try {
      await firestoreService.setDocument(
        collectionName,
        id,
        toFirestore(model),
      );
      return true;
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to create document with ID: $e');
      return false;
    }
  }

  Future<Map<String, bool>> createBatchWithIds(Map<String, T> modelsWithIds) async {
    final Map<String, bool> results = {};

    try {
      for (var entry in modelsWithIds.entries) {
        final success = await firestoreService.setDocument(
          collectionName,
          entry.key, // Custom ID
          toFirestore(entry.value), // Model data
        );
        results[entry.key] = true;
      }
      return results;
    } catch (e) {
      DevLog.eWithTag("BaseRepo", "Failed to create documents: $e");
      return results;
    }
  }

  /// Atomic = "All or Nothing"
  /// Atomic (Batch):
  ///
  /// ✅ All 5 shops created → Success
  /// ❌ 0 shops created → One failed, all rolled back
  /// No partial data!
  ///
  /// Non-Atomic (Loop):
  ///
  /// ✅ 3 shops created → Then failed
  /// ❌ 2 shops missing → But first 3 are in database
  /// Partial data = messy!
  Future<List<String>> createBatchWithIdsAtomic(
      Map<String, T> modelsWithIds
      ) async {
    if (modelsWithIds.isEmpty) return [];

    try {
      final batch = FirebaseFirestore.instance.batch();
      final List<String> docIds = [];

      for (var entry in modelsWithIds.entries) {
        final docRef = FirebaseFirestore.instance
            .collection(collectionName)
            .doc(entry.key); // Use custom ID

        batch.set(docRef, toFirestore(entry.value));
        docIds.add(entry.key);
      }

      // Execute all writes atomically
      await batch.commit();

      DevLog.iWithTag("BaseRepo", "Created ${docIds.length} documents with custom IDs");
      return docIds;

    } catch (e) {
      DevLog.eWithTag("BaseRepo", "Failed to batch create: $e");
      return [];
    }
  }

  // ✅ Clear entire collection
  Future<bool> clearCollection() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .get();

      // Delete all documents one by one
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      DevLog.iWithTag("BaseRepo",
          "Cleared ${snapshot.docs.length} documents from $collectionName");
      return true;

    } catch (e) {
      DevLog.eWithTag("BaseRepo", "Failed to clear collection: $e");
      return false;
    }
  }

  // Read by ID
  Future<T?> getById(String id) async {
    try {
      final doc = await firestoreService.getDocument(collectionName, id);
      if (doc.exists) {
        return fromFirestore(doc);
      }
      return null;
    } catch (e) {
      e.printError();
      DevLog.eWithTag("BaseRepo", 'Failed to get document: $e');
      return null;
    }
  }

  // Read all
  Future<List<T>?> fetchAll() async {
    try {
      final snapshot = await firestoreService.getCollection(collectionName);
      return snapshot.docs.map((doc) => fromFirestore(doc)).toList();
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to get all documents: $e');
    }
    return null;
  }

  // Future<List<T>?> fetchAllFilter(String ownerUid) async {
  //   try {
  //     final snapshot = await FirebaseFirestore.instance
  //         .collection(collectionName)
  //         .where('owner_uids', arrayContains: ownerUid)
  //         .get();
  //
  //     return snapshot.docs
  //         .map((doc) => fromFirestore(doc))
  //         .toList();
  //   } catch (e) {
  //     DevLog.eWithTag(
  //       "BaseRepo",
  //       'Failed to get documents by owner_uid: $e',
  //     );
  //   }
  //   return null;
  // }


  // Read all
  Future<List<T>?> fetchAllShortBy(String orderBy,{
    bool descending = false,
  }) async {
    try {
      final snapshot = await firestoreService.getCollection(
        collectionName,
        orderBy: orderBy,
        descending: descending,
      );
      return snapshot.docs.map((doc) => fromFirestore(doc)).toList();
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to get all documents: $e');
    }
    return null;
  }

  // Update
  Future<bool> update(String id, T model) async {
    try {
      await firestoreService.updateDocument(
        collectionName,
        id,
        toFirestore(model),
      );
      return true;
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to update document: $e');
      return false;
    }
  }


  // Update specific fields
  Future<void> updateFields(String id, Map<String, dynamic> fields) async {
    try {
      await firestoreService.updateDocument(collectionName, id, fields);
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to update fields: $e');
    }
  }

  // Delete
  Future<void> delete(String id) async {
    try {
      await firestoreService.deleteDocument(collectionName, id);
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to delete document: $e');
    }
  }

  // Check exists
  Future<bool> exists(String id) async {
    try {
      final doc = await firestoreService.getDocument(collectionName, id);
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  // Stream by ID
  Stream<T?> streamById(String id) {
    return firestoreService.streamDocument(collectionName, id).map((doc) {
      if (doc.exists) {
        return fromFirestore(doc);
      }
      return null;
    });
  }

  // Stream all
  Stream<List<T>> streamAll() {
    return firestoreService.streamCollection(collectionName).map(
          (snapshot) => snapshot.docs.map((doc) => fromFirestore(doc)).toList(),
    );
  }

  // Query where
  Future<List<T>?> fetchList({
    required String field,
    required dynamic value,
    int? limit,
    QueryCondition queryCondition = QueryCondition.isEqualTo,
    String? orderBy,
    bool descending = false,
  }) async {
    try {
      final snapshot = await firestoreService.getCollectionWhere(
        collectionName,
        field: field,
        value: value,
        limit: limit,
        orderBy: orderBy,
        descending: descending,
        queryCondition: queryCondition,
      );

      return snapshot.docs.map((doc) => fromFirestore(doc)).toList();
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to query documents: $e');
      return null;
    }
  }

  // Stream where
  Stream<List<T>> streamWhere({
    required String field,
    required dynamic value,
  }) {
    return firestoreService
        .streamCollectionWhere(collectionName, field: field, value: value)
        .map((snapshot) =>
        snapshot.docs.map((doc) => fromFirestore(doc)).toList());
  }

  Future<T?> findBy(
      String field,
      String value, {
        bool caseSensitive = true,
        QueryCondition queryCondition = QueryCondition.isEqualTo,
      }) async {
    final normalizedValue = caseSensitive
        ? value.trim()
        : value.trim().toLowerCase();

    final list = await fetchList(
      field: field,
      value: normalizedValue,
      limit: 1,
      queryCondition: queryCondition
    );

    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  Future<List<T>?> fetchListBy(
      String field,
      String value,
      {
        bool caseSensitive = true,
        QueryCondition queryCondition = QueryCondition.isEqualTo,
        String? orderBy,
        bool descending = false,
      }) async {
    final normalizedValue = caseSensitive
        ? value.trim()
        : value.trim().toLowerCase();

    final list = await fetchList(
      field: field,
      value: normalizedValue,
      queryCondition: queryCondition,
      orderBy: orderBy,
      descending: descending
    );

    if (list == null || list.isEmpty) return null;
    return list;
  }

}