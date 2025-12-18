import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../widgets/app_drawer.dart';
import 'notes_screen.dart';
import 'tasks_screen.dart';
import 'finance_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;
  final List<Widget> _screens = [
    const TasksScreen(),
    const NotesScreen(),
    const FinanceScreen(),
  ];
  final List<String> _titles = [tasksModule, notesModule, financeModule];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
      ),
      drawer: const AppDrawer(),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: kNavBarUnselected,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.check_circle_outline),
                  activeIcon: Icon(Icons.check_circle, size: 30),
                  label: tasksModule,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.note_outlined),
                  activeIcon: Icon(Icons.note, size: 30),
                  label: notesModule,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.attach_money_outlined),
                  activeIcon: Icon(Icons.attach_money, size: 30),
                  label: financeModule,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
