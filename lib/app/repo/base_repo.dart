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
  Future<List<T>?> getAll() async {
    try {
      final snapshot = await firestoreService.getCollection(collectionName);
      return snapshot.docs.map((doc) => fromFirestore(doc)).toList();
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to get all documents: $e');
    }
    return null;
  }

  // Update
  Future<void> update(String id, T model) async {
    try {
      await firestoreService.updateDocument(
        collectionName,
        id,
        toFirestore(model),
      );
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to update document: $e');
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
  Future<List<T>?> getWhere({
    required String field,
    required dynamic value,
    int? limit,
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
      );

      return snapshot.docs.map((doc) => fromFirestore(doc)).toList();
    } catch (e) {
      DevLog.eWithTag("BaseRepo", 'Failed to query documents: $e');
      return null;
    }
  }


  /// Get the first document matching a field (uses limit = 1)
  Future<T?> getFirstWhere({
    required String field,
    required dynamic value,
    String? orderBy,
    bool descending = false,
  }) async {
    final list = await getWhere(
      field: field,
      value: value,
      limit: 1,
      orderBy: orderBy,
      descending: descending,
    );

    if (list == null || list.isEmpty) return null;
    return list.first;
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
}