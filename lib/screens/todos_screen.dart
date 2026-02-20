import 'package:flutter/material.dart';

class TodosScreen extends StatefulWidget {
  final void Function(int) onXpGain;

  const TodosScreen({super.key, required this.onXpGain});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  final List<_Todo> _todos = [
    _Todo('Buy notebook'),
    _Todo('Call friend'),
    _Todo('Clean desk'),
  ];

  void _toggleTodo(int index) {
    setState(() {
      final todo = _todos[index];
      todo.done = !todo.done;

      if (todo.done) {
        widget.onXpGain(7); // 👈 medium XP
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _todos.length,
      itemBuilder: (context, index) {
        final todo = _todos[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Checkbox(
              value: todo.done,
              activeColor: const Color.fromARGB(255, 0, 255, 34),
              onChanged: (_) => _toggleTodo(index),
            ),
            title: Text(
              todo.title,
              style: TextStyle(
                decoration: todo.done ? TextDecoration.lineThrough : null,
                color: todo.done ? Colors.grey : Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Todo {
  final String title;
  bool done;

  _Todo(this.title) : done = false;
}
