import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/inventory_provider.dart';
import 'recipe_suggestion_screen.dart';

class InventoryItemsTab extends ConsumerWidget {
  const InventoryItemsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // -------------------------------
          // 🔥 AI RECIPE SUGGESTION BUTTON
          // -------------------------------
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.restaurant),
              label: const Text('Suggest Recipe'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecipeSuggestionScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // -------------------------------
          // INVENTORY LIST
          // -------------------------------
          Expanded(
            child: inventory.normalItems.isEmpty
                ? const Center(child: Text('No items in inventory'))
                : ListView.builder(
                    itemCount: inventory.normalItems.length,
                    itemBuilder: (_, index) {
                      final item = inventory.normalItems[index];

                      final daysLeft = item.expiryDate
                          .difference(DateTime.now())
                          .inDays;

                      final isExpiringSoon = daysLeft <= 3;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(item.name),
                          subtitle: Text(
                            'Qty: ${item.quantity} | Expires in $daysLeft days',
                            style: TextStyle(
                              color: isExpiringSoon
                                  ? Colors.redAccent
                                  : Colors.grey,
                            ),
                          ),
                          trailing: isExpiringSoon
                              ? const Icon(
                                  Icons.warning,
                                  color: Colors.redAccent,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
