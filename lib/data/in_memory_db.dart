// قاعدة بيانات وهمية في الذاكرة
import 'dart:math';

class InMemoryDB {
  static List<Map<String, String>> users = [
    {'username': 'ali', 'password': '1234', 'name': 'علي', 'salary': '10000', 'profile': ''},
  ];
  static Map<String, dynamic>? currentUser;

  static List<Map<String, dynamic>> notes = [];
  static List<Map<String, dynamic>> tasks = [];
  static List<Map<String, dynamic>> transactions = [];

  static void addUser(Map<String, String> user) {
    users.add(user);
  }

  static bool login(String username, String password) {
    final user = users.firstWhere(
      (u) => u['username'] == username && u['password'] == password,
      orElse: () => {},
    );
    if (user.isNotEmpty) {
      currentUser = Map<String, dynamic>.from(user);
      return true;
    }
    return false;
  }

  static void logout() {
    currentUser = null;
  }

  static void updateCurrentUser(Map<String, String> data) {
    if (currentUser != null) {
      currentUser!.addAll(data);
    }
  }

  // Notes
  static void addNote(String content) {
    notes.add({
      'content': content,
      'timestamp': DateTime.now(),
      'id': Random().nextInt(1000000),
      'user': currentUser?['username'],
    });
  }

  static void editNote(int id, String content) {
    final note = notes.firstWhere((n) => n['id'] == id);
    note['content'] = content;
    note['timestamp'] = DateTime.now();
  }

  static void deleteNote(int id) {
    notes.removeWhere((n) => n['id'] == id);
  }

  // Tasks
  static void addTask(Map<String, dynamic> task) {
    task['id'] = Random().nextInt(1000000);
    task['user'] = currentUser?['username'];
    tasks.add(task);
  }

  static void editTask(int id, Map<String, dynamic> task) {
    final t = tasks.firstWhere((n) => n['id'] == id);
    t.addAll(task);
  }

  static void deleteTask(int id) {
    tasks.removeWhere((n) => n['id'] == id);
  }

  // Transactions
  static void addTransaction(Map<String, dynamic> tx) {
    tx['id'] = Random().nextInt(1000000);
    tx['user'] = currentUser?['username'];
    transactions.add(tx);
  }

  static void deleteTransaction(int id) {
    transactions.removeWhere((n) => n['id'] == id);
  }
}
