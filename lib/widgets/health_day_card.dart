import 'package:flutter/material.dart';

class HealthDayCard extends StatelessWidget {
  const HealthDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Health summary for this day'),
      ),
    );
  }
}
