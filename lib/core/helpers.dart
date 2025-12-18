// دوال مساعدة مشتركة
import 'package:flutter/material.dart';

String formatDate(DateTime date) {
  return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
}

void showAppDialog(BuildContext context, String title, String content) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, textDirection: TextDirection.rtl),
      content: Text(content, textDirection: TextDirection.rtl),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق', textDirection: TextDirection.rtl),
        ),
      ],
    ),
  );
}
