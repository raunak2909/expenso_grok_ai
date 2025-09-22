// lib/widgets/expense_list.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';

class ExpenseList extends StatelessWidget {
  const ExpenseList({super.key});

  @override
  Widget build(BuildContext context) {
    final expenses = Provider.of<ExpenseProvider>(context).expenses;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? Colors.purpleAccent : Colors.cyanAccent;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            dense: true, // Make ListTile more compact
            leading: CircleAvatar(
              backgroundColor: accentColor,
              child: Icon(Icons.money_off, color: isDark ? Colors.black : Colors.white),
            ),
            title: Text(
              expense.title,
              style: GoogleFonts.orbitron(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${expense.category} - ${DateFormat('yyyy-MM-dd').format(expense.date)}'),
            trailing: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 48, // Limit the height of the trailing Column
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Minimize Column size
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), // Reduced font size
                  ),
                  Flexible(
                    child: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      iconSize: 20, // Smaller icon size
                      padding: EdgeInsets.zero, // Reduce padding
                      constraints: const BoxConstraints(), // Remove default constraints
                      onPressed: () => Provider.of<ExpenseProvider>(context, listen: false).deleteExpense(expense.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}