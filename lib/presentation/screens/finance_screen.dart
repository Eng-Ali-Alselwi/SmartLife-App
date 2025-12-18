import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/helpers.dart';
import '../../data/in_memory_db.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  List<Map<String, dynamic>> get userTxs => InMemoryDB.transactions
      .where((t) => t['user'] == InMemoryDB.currentUser?['username'])
      .toList();

  double get totalIncome => userTxs.where((t) => t['type'] == income).fold(0.0, (a, b) => a + (b['amount'] as double));
  double get totalExpense => userTxs.where((t) => t['type'] == expense).fold(0.0, (a, b) => a + (b['amount'] as double));
  double get salaryVal => double.tryParse(InMemoryDB.currentUser?['salary'] ?? '0') ?? 0;
  double get remaining => salaryVal + totalIncome - totalExpense;
  bool get overBudget => (totalExpense / (salaryVal == 0 ? 1 : salaryVal)) > 0.8;

  void _addTransaction() async {
    String type = income;
    String cat = '';
    String desc = '';
    double amount = 0;
    DateTime date = DateTime.now();
    await showDialog(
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
                        const Icon(Icons.attach_money, color: kPrimaryColor),
                        SizedBox(width: 8),
                        Text('إضافة معاملة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: kPrimaryColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: InputDecoration(
                        labelText: 'النوع',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                        prefixIcon: const Icon(Icons.category),
                      ),
                      items: [income, expense]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => type = v ?? income),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: category,
                        prefixIcon: const Icon(Icons.label),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                      ),
                      onChanged: (v) => cat = v,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: description,
                        prefixIcon: const Icon(Icons.description),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                      ),
                      onChanged: (v) => desc = v,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'المبلغ',
                        prefixIcon: const Icon(Icons.money),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: kBackgroundColor,
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => amount = double.tryParse(v) ?? 0,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('التاريخ:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(formatDate(date)),
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: date,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => date = picked);
                          },
                        ),
                      ],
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
                            if (cat.isEmpty || amount == 0) return;
                            InMemoryDB.addTransaction({
                              'type': type,
                              'amount': amount,
                              'category': cat,
                              'description': desc,
                              'date': date,
                            });
                            setState(() {});
                            Navigator.pop(context);
                          },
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
            ),
          ),
        );
      },
    );
    setState(() {});
  }

  void _deleteTx(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(warning),
        content: const Text('هل تريد حذف هذه المعاملة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(cancel),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => InMemoryDB.deleteTransaction(id));
              Navigator.pop(context);
            },
            child: const Text(delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$salary: $salaryVal'),
                      Text('$remaining: ${remaining.toStringAsFixed(2)}'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$totalIncome: ${totalIncome.toStringAsFixed(2)}'),
                      Text('$totalExpense: ${totalExpense.toStringAsFixed(2)}'),
                    ],
                  ),
                  if (overBudget)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('لقد تجاوزت ٨٠٪ من الراتب!', style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: userTxs.isEmpty
                ? const Center(child: Text('لا توجد معاملات'))
                : ListView.builder(
                    itemCount: userTxs.length,
                    itemBuilder: (context, i) {
                      final tx = userTxs[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text('${tx['category']} - ${tx['amount']}'),
                          subtitle: Text('${tx['description']}\n${formatDate(tx['date'])}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteTx(tx['id']),
                          ),
                          leading: Icon(
                            tx['type'] == income ? Icons.arrow_downward : Icons.arrow_upward,
                            color: tx['type'] == income ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        child: const Icon(Icons.add),
        tooltip: add,
      ),
    );
  }
}
