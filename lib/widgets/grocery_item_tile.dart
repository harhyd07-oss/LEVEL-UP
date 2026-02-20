import 'package:flutter/material.dart';
import '../models/grocery_item.dart';

class GroceryItemTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onToggle;

  const GroceryItemTile({
    super.key,
    required this.item,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: item.isBought,
          activeColor: const Color.fromARGB(255, 0, 255, 38),
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.isBought ? TextDecoration.lineThrough : null,
            color: item.isBought ? Colors.grey : Colors.white,
          ),
        ),
        subtitle: Text(
          '${item.quantity} • ${item.category}',
          style: TextStyle(color: item.isBought ? Colors.grey : Colors.white70),
        ),
      ),
    );
  }
}
