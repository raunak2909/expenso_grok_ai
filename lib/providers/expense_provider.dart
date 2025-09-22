// lib/providers/expense_provider.dart
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/expense.dart';

class ExpenseProvider with ChangeNotifier {
  final Box<Expense> _expenseBox = Hive.box<Expense>('expenses');
  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCategory;

  ExpenseProvider() {
    _expenses = _expenseBox.values.toList();
    _filteredExpenses = _expenses;
    notifyListeners();
  }

  List<Expense> get expenses => _filteredExpenses;

  void addExpense(String title, double amount, DateTime date, String category) {
    final expense = Expense(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      date: date,
      category: category,
    );
    _expenseBox.put(expense.id, expense);
    _expenses.add(expense);
    _applyFilters();
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenseBox.delete(id);
    _expenses.removeWhere((exp) => exp.id == id);
    _applyFilters();
    notifyListeners();
  }

  void searchExpenses(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void filterByDate(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    _applyFilters();
    notifyListeners();
  }

  void filterByCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredExpenses = _expenses.where((exp) {
      bool matchesSearch = exp.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          exp.category.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesDate = (_startDate == null || exp.date.isAfter(_startDate!)) &&
          (_endDate == null || exp.date.isBefore(_endDate!.add(const Duration(days: 1))));
      bool matchesCategory = _selectedCategory == null || exp.category == _selectedCategory;
      return matchesSearch && matchesDate && matchesCategory;
    }).toList();
  }

  List<String> get categories => _expenses.map((e) => e.category).toSet().toList();
}