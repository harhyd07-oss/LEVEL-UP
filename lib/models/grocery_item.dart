class GroceryItem {
  final String name;
  final String quantity;
  final String category;
  bool isBought;

  GroceryItem({
    required this.name,
    required this.quantity,
    required this.category,
    this.isBought = false,
  });
}
