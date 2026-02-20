import 'package:flutter/material.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Icon(Icons.chevron_left),
          Text('February 2026', style: TextStyle(fontWeight: FontWeight.bold)),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
