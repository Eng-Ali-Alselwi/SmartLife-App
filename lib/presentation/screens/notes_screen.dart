import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/helpers.dart';
import '../../data/in_memory_db.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> get userNotes => InMemoryDB.notes
      .where((n) => n['user'] == InMemoryDB.currentUser?['username'])
      .toList();

  void _addNote() async {
    final content = await showDialog<String>(
      context: context,
      builder: (context) {
        String text = '';
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: kSurfaceColor,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.note_add, color: kPrimaryColor),
                    SizedBox(width: 8),
                    Text('إضافة ملاحظة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: kPrimaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  autofocus: true,
                  maxLines: 5,
                  onChanged: (v) => text = v,
                  decoration: InputDecoration(
                    hintText: 'اكتب ملاحظتك هنا...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: kBackgroundColor,
                  ),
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
                      onPressed: () => Navigator.pop(context, text),
                      icon: const Icon(Icons.add),
                      label: const Text(add),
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
        );
      },
    );
    if (content != null && content.trim().isNotEmpty) {
      setState(() => InMemoryDB.addNote(content.trim()));
    }
  }

  void _editNote(Map<String, dynamic> note) async {
    String text = note['content'];
    final content = await showDialog<String>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: kSurfaceColor,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_note, color: kPrimaryColor),
                    SizedBox(width: 8),
                    Text('تعديل الملاحظة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: kPrimaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  autofocus: true,
                  maxLines: 5,
                  controller: TextEditingController(text: text),
                  onChanged: (v) => text = v,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: kBackgroundColor,
                  ),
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
                      onPressed: () => Navigator.pop(context, text),
                      icon: const Icon(Icons.save),
                      label: const Text(save),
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
        );
      },
    );
    if (content != null && content.trim().isNotEmpty) {
      setState(() => InMemoryDB.editNote(note['id'], content.trim()));
    }
  }

  void _deleteNote(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(warning),
        content: const Text('هل تريد حذف هذه الملاحظة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(cancel),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => InMemoryDB.deleteNote(id));
              Navigator.pop(context);
            },
            child: const Text(delete),
          ),
        ],
      ),
    );
  }

  void _showNoteDetail(Map<String, dynamic> note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفاصيل الملاحظة'),
        content: Text(note['content']),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: userNotes.isEmpty
          ? const Center(child: Text('لا توجد ملاحظات بعد'))
          : ListView.builder(
              itemCount: userNotes.length,
              itemBuilder: (context, i) {
                final note = userNotes[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(
                      note['content'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(formatDate(note['timestamp'])),
                    onTap: () => _showNoteDetail(note),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editNote(note),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteNote(note['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
        tooltip: add,
      ),
    );
  }
}
