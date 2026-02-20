import '../data/inventory_item.dart';

/// Sort items by expiry (soonest first)
List<InventoryItem> sortByExpiry(List<InventoryItem> items) {
  return [...items]..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
}

/// Get items that are expiring soon (next X days)
List<InventoryItem> expiringSoon(List<InventoryItem> items, {int days = 3}) {
  final now = DateTime.now();
  return items.where((item) {
    return item.expiryDate.isBefore(now.add(Duration(days: days)));
  }).toList();
}

/// Detect staples that need restocking
List<InventoryItem> staplesToRestock(List<InventoryItem> items) {
  return items.where((item) {
    return item.isStaple && item.quantity <= item.minThreshold;
  }).toList();
}
