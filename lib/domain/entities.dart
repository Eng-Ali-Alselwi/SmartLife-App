// الكيانات الأساسية
class Note {
  final int id;
  final String content;
  final DateTime timestamp;
  Note({required this.id, required this.content, required this.timestamp});
}

class Task {
  final int id;
  final String title;
  final String description;
  final DateTime dueDate;
  final int priority;
  final bool isDone;
  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.isDone,
  });
}

class Transaction {
  final int id;
  final String type; // دخل أو مصروف
  final double amount;
  final String category;
  final String description;
  final DateTime date;
  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });
}
