import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/inventory_provider.dart';

class StaplesTab extends ConsumerWidget {
  const StaplesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);

    if (inventory.stapleItems.isEmpty) {
      return const Center(child: Text('No staples added yet'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: inventory.stapleItems.length,
      itemBuilder: (_, index) {
        final item = inventory.stapleItems[index];

        final needsRestock = item.quantity <= item.minThreshold;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(item.name),
            subtitle: Text(
              'Qty: ${item.quantity} | Min: ${item.minThreshold}',
              style: TextStyle(
                color: needsRestock ? Colors.orangeAccent : Colors.grey,
              ),
            ),
            trailing: needsRestock
                ? const Icon(Icons.shopping_cart, color: Colors.orangeAccent)
                : const Icon(Icons.check_circle, color: Colors.green),
          ),
        );
      },
    );
  }
}
