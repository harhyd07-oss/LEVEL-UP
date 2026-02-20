import 'package:flutter/material.dart';
import 'todos_screen.dart';
import 'streaks_screen.dart';
import '../models/player.dart';
import '../widgets/page_header.dart';
import 'groceries_screen.dart';
import 'tasks_screen.dart';
import '../models/streak_tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final Player _player = Player();
  final StreakTracker _streakTracker = StreakTracker();

  void _gainXp(int amount) {
    setState(() {
      _player.addXp(amount);
    });

    
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onTaskCompletedToday() {
    setState(() {
      _streakTracker.markTodayComplete();
      _streakTracker.retainLastMonths(12);
    });
  }

  @override
  void initState() {
    super.initState();
    debugPrint('INITSTATE CALLED');
  }

  @override
  Widget build(BuildContext context) {
    final List<String> titles = ['Tasks', 'Streaks', 'To-do\'s', 'Groceries'];

    final List<Widget> screens = [
      TasksScreen(
        onXpGain: _gainXp,
        onTaskCompletedToday: _onTaskCompletedToday,
      ),
      StreaksScreen(streakTracker: _streakTracker),
      TodosScreen(onXpGain: _gainXp),
      const GroceriesScreen(),
    ];

    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: Colors.black),
      body: ListView(
        children: [
          PageHeader(
            title: titles[_selectedIndex],
            icon: _selectedIndex == 3 ? Icons.shopping_bag : null,
            player: _player,
          ),
          const Divider(height: 1),
          SizedBox(
            height:
                MediaQuery.of(context).size.height -
                kToolbarHeight -
                kBottomNavigationBarHeight -
                40,
            child: screens[_selectedIndex],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color.fromARGB(255, 129, 30, 196),
        unselectedItemColor: const Color.fromARGB(255, 122, 121, 121),
        backgroundColor: Colors.black,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.loop), label: 'Tasks'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Streaks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'To-do\'s',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Groceries',
          ),
        ],
      ),
    );
  }
}
