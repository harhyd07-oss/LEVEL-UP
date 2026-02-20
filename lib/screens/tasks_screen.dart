import 'package:flutter/material.dart';

class TasksScreen extends StatefulWidget {
  final void Function(int) onXpGain;
  final VoidCallback onTaskCompletedToday;

  const TasksScreen({
    super.key,
    required this.onXpGain,
    required this.onTaskCompletedToday,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _hasCompletedTaskToday = false;
  final List<_Task> _tasks = [
    _Task('Workout'),
    _Task('Study DSA'),
    _Task('Revise notes'),
  ];

  void _toggleTask(int index) {
    setState(() {
      final task = _tasks[index];
      task.completed = !task.completed;

      if (task.completed) {
        widget.onXpGain(10);

        if (!_hasCompletedTaskToday) {
          _hasCompletedTaskToday = true;
          widget.onTaskCompletedToday();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tasks.length,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Checkbox(
              value: task.completed,
              activeColor: const Color.fromARGB(255, 0, 244, 37),
              onChanged: (_) => _toggleTask(index),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.completed ? TextDecoration.lineThrough : null,
                color: task.completed ? Colors.grey : Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Task {
  final String title;
  bool completed;

  _Task(this.title) : completed = false;
}
