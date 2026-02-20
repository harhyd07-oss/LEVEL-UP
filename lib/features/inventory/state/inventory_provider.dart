import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/inventory_item.dart';
import '../utils/inventory_intelligence.dart';

/// ===============================
/// STATE
/// ===============================

class InventoryState {
  final List<InventoryItem> items;

  const InventoryState({required this.items});

  factory InventoryState.initial() {
    return const InventoryState(items: []);
  }

  /// Normal inventory (non-staples)
  List<InventoryItem> get normalItems =>
      items.where((i) => !i.isStaple).toList();

  /// Staples inventory
  List<InventoryItem> get stapleItems =>
      items.where((i) => i.isStaple).toList();

  /// Items expiring soon
  List<InventoryItem> expiringSoonItems({int days = 3}) =>
      expiringSoon(items, days: days);

  /// Staples that need restocking
  List<InventoryItem> get staplesToRestockItems => staplesToRestock(items);
}

/// ===============================
/// PROVIDER
/// ===============================

final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, InventoryState>(
      (ref) => InventoryNotifier(),
    );

/// ===============================
/// NOTIFIER
/// ===============================

class InventoryNotifier extends StateNotifier<InventoryState> {
  InventoryNotifier() : super(InventoryState.initial());

  /// Add a new item
  void addItem(InventoryItem item) {
    state = InventoryState(items: [...state.items, item]);
  }

  /// Update quantity (used when consuming items)
  void updateQuantity(String itemId, int newQuantity) {
    state = InventoryState(
      items: state.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(quantity: newQuantity);
        }
        return item;
      }).toList(),
    );
  }

  /// Mark an item as staple
  void markAsStaple(String itemId, {required int minThreshold}) {
    state = InventoryState(
      items: state.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(isStaple: true, minThreshold: minThreshold);
        }
        return item;
      }).toList(),
    );
  }

  /// Remove an item completely
  void removeItem(String itemId) {
    state = InventoryState(
      items: state.items.where((i) => i.id != itemId).toList(),
    );
  }

  /// Consume 1 unit (safe helper)
  void consumeItem(String itemId) {
    final item = state.items.firstWhere((i) => i.id == itemId);

    if (item.quantity <= 0) return;

    updateQuantity(itemId, item.quantity - 1);
  }
}
