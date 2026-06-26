import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../services/item_service.dart';

class ItemProvider extends ChangeNotifier {
  final ItemService _itemService = ItemService();
  String _searchQuery = "";
  String _selectedCategory = "All Items";

  bool _isPosting = false;
  String? _postError;

  bool get isPosting => _isPosting;
  String? get postError => _postError;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Stream stays simple — no filtering here
  Stream<List<ItemModel>> get itemsStream => _itemService.getItemsStream();

  Future<bool> postItem(ItemModel item) async {
    _isPosting = true;
    _postError = null;
    notifyListeners();

    final error = await _itemService.createItem(item);

    _isPosting = false;
    _postError = error;
    notifyListeners();

    return error == null; // true = success
  }

  // Filtering is done as a pure function — call this in the UI
  List<ItemModel> applyFilters(List<ItemModel> items) {
    return items.where((item) {
      final titleMatch = item.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final descMatch = item.description.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesSearch = _searchQuery.isEmpty || titleMatch || descMatch;

      final matchesCategory =
          _selectedCategory == "All Items" ||
          item.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void updateCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
