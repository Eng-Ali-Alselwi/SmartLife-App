import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/helpers.dart';
import '../../data/in_memory_db.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> get userTasks => InMemoryDB.tasks
      .where((t) => t['user'] == InMemoryDB.currentUser?['username'])
      .toList();

  List<Map<String, dynamic>> get uncompleted => userTasks.where((t) => t['isDone'] == false).toList();
  List<Map<String, dynamic>> get completed => userTasks.where((t) => t['isDone'] == true).toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _addOrEditTask({Map<String, dynamic>? task}) async {
    final isEdit = task != null;
    String title = task?['title'] ?? '';
    String desc = task?['description'] ?? '';
    DateTime? dueDate = task?['dueDate'];
    int priority = task?['priority'] ?? 1;
    bool isDone = task?['isDone'] ?? false;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: kSurfaceColor,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(isEdit ? Icons.edit : Icons.add_task, color: kPrimaryColor),
                        const SizedBox(width: 8),
                        Text(isEdit ? edit : add, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: kPrimaryColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'العنوان',
                        prefixIcon: const Icon(Icons.title),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                      ),
                      controller: TextEditingController(text: title),
                      onChanged: (v) => title = v,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'الوصف',
                        prefixIcon: const Icon(Icons.description),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                      ),
                      controller: TextEditingController(text: desc),
                      onChanged: (v) => desc = v,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('الأولوية', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: priority,
                          items: [1, 2, 3, 4, 5]
                              .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text('$e'),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => priority = v ?? 1),
                        ),
                        const Spacer(),
                        Icon(Icons.flag, color: kAccentColor),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('تاريخ الاستحقاق:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(dueDate != null ? '${dueDate!.year}/${dueDate!.month}/${dueDate!.day}' : 'غير محدد'),
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: dueDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => dueDate = picked);
                          },
                        ),
                      ],
                    ),
                    if (isEdit)
                      CheckboxListTile(
                        value: isDone,
                        onChanged: (v) => setState(() => isDone = v ?? false),
                        title: const Text('منتهية'),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(foregroundColor: kPrimaryColor),
                          child: const Text(cancel),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (title.isEmpty || desc.isEmpty || dueDate == null) return;
                            Navigator.pop(context, {
                              'title': title,
                              'description': desc,
                              'dueDate': dueDate,
                              'priority': priority,
                              'isDone': isDone,
                            });
                          },
                          icon: Icon(isEdit ? Icons.save : Icons.add),
                          label: Text(isEdit ? save : add),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (result != null) {
      if (isEdit) {
        InMemoryDB.editTask(task!['id'], result);
      } else {
        InMemoryDB.addTask(result);
      }
      setState(() {});
    }
    setState(() {});
  }

  void _deleteTask(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(warning),
        content: const Text('هل تريد حذف هذه المهمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(cancel),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => InMemoryDB.deleteTask(id));
              Navigator.pop(context);
            },
            child: const Text(delete),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _sortTasks(List<Map<String, dynamic>> tasks) {
    tasks.sort((a, b) {
      // Lower number = higher priority (1 is highest)
      if (a['priority'] != b['priority']) {
        return a['priority'].compareTo(b['priority']);
      }
      // If priority is equal, sort by older date first
      final aDate = a['dueDate'] as DateTime?;
      final bDate = b['dueDate'] as DateTime?;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return aDate.compareTo(bDate);
    });
    return tasks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'غير منتهية'),
              Tab(text: 'منتهية'),
              Tab(text: 'كل المهام'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTaskList(_sortTasks(uncompleted)),
                _buildTaskList(_sortTasks(completed)),
                _buildTaskList(_sortTasks(userTasks)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditTask(),
        child: const Icon(Icons.add),
        tooltip: add,
      ),
    );
  }

  Widget _buildTaskList(List<Map<String, dynamic>> tasks) {
    if (tasks.isEmpty) {
      return const Center(child: Text('لا توجد مهام'));
    }
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, i) {
        final task = tasks[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(task['title']),
            subtitle: Text('${task['description']}\n${formatDate(task['dueDate'])}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _addOrEditTask(task: task),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteTask(task['id']),
                ),
              ],
            ),
            leading: Checkbox(
              value: task['isDone'],
              onChanged: (v) {
                setState(() {
                  InMemoryDB.editTask(task['id'], {'isDone': v});
                });
              },
            ),
          ),
        );
      },
    );
  }
}
