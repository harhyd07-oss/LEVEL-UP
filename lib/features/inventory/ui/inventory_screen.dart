import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/inventory_provider.dart';
import 'inventory_items_tab.dart';
import 'staples_tab.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inventory'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Inventory'),
              Tab(text: 'Staples'),
            ],
          ),
        ),
        body: const TabBarView(children: [InventoryItemsTab(), StaplesTab()]),
      ),
    );
  }
}
