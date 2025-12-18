import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../data/in_memory_db.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';
import '../screens/notes_screen.dart';
import '../screens/finance_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = InMemoryDB.currentUser;
    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Text(user?['username'] ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: kPrimaryColor,
              radius: 32,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/topdevelopers.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Text(
                    (user?['name'] ?? '').isNotEmpty ? user!['name'][0] : '',
                    style: const TextStyle(fontSize: 32, color: Colors.white),
                  ),
                ),
              ),
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kDrawerHeaderGradientStart, kDrawerHeaderGradientEnd],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.check_circle),
            title: const Text(tasksModule),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainScreen(initialIndex: 0)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.note),
            title: const Text(notesModule),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainScreen(initialIndex: 1)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.attach_money),
            title: const Text(financeModule),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainScreen(initialIndex: 2)),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text(aboutUs),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: appName,
                applicationVersion: '1.0',
                children: [Text(featuresDesc)],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text(logout),
            onTap: () {
              InMemoryDB.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
