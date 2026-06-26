// lib/services/item_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item_model.dart';

class ItemService {
  final CollectionReference _itemsCollection = FirebaseFirestore.instance
      .collection('items');

  Future<String?> createItem(ItemModel item) async {
    try {
      await _itemsCollection.add(item.toMap());
      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  Stream<List<ItemModel>> getItemsStream() {
    return _itemsCollection
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ItemModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }
}
