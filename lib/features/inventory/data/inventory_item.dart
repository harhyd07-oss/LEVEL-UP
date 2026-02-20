class InventoryItem {
  final String id;
  final String name;
  final int quantity;
  final DateTime expiryDate;
  final String category;

  final bool isStaple;
  final int minThreshold;

  InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.expiryDate,
    required this.category,
    this.isStaple = false,
    this.minThreshold = 0,
  });

  InventoryItem copyWith({
    int? quantity,
    DateTime? expiryDate,
    bool? isStaple,
    int? minThreshold,
  }) {
    return InventoryItem(
      id: id,
      name: name,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      category: category,
      isStaple: isStaple ?? this.isStaple,
      minThreshold: minThreshold ?? this.minThreshold,
    );
  }
}
