import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';

enum ReportPeriod { monthly, yearly }

class CategoryReportItem extends Equatable {
  final String categoryId;
  final String categoryName;
  final int iconCodePoint;
  final int colorValue;
  final double totalAmount;
  final int transactionCount;
  final double percentage;

  const new({
    required this.categoryId,
    required this.categoryName,
    required this.iconCodePoint,
    required this.colorValue,
    required this.totalAmount,
    required this.transactionCount,
    required this.percentage,
  });
  Color get color => Color(colorValue);
  // ignore: non_const_argument_for_const_parameter
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    iconCodePoint,
    colorValue,
    totalAmount,
    transactionCount,
    percentage,
  ];
}

class ReportState extends Equatable {
  final ReportPeriod period;
  final DateTime selectedDate;
  final List<TransactionModel> allTransactions;
  final int? selectedCategoryIndex;

  const new({
    required this.period,
    required this.selectedDate,
    required this.allTransactions,
    this.selectedCategoryIndex,
  });

  bool _matchPeriod(DateTime dt, DateTime target) {
    final localDt = dt.toLocal();
    if (period == ReportPeriod.monthly) {
      return localDt.year == target.year && localDt.month == target.month;
    }
    return localDt.year == target.year;
  }

  DateTime get _previousDate => period == ReportPeriod.monthly
      ? DateTime(selectedDate.year, selectedDate.month - 1)
      : DateTime(selectedDate.year - 1);

  List<TransactionModel> get currentTransactions => allTransactions
      .where((t) => _matchPeriod(t.dateTime, selectedDate))
      .toList();

  List<TransactionModel> get previousTransactions => allTransactions
      .where((t) => _matchPeriod(t.dateTime, _previousDate))
      .toList();

  double get totalIncome => currentTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => currentTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netSaving => totalIncome - totalExpense;

  double get savingsRate => totalIncome > 0
      ? ((netSaving / totalIncome) * 100).clamp(-999, 100)
      : 0.0;

  double get prevIncome => previousTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get prevExpense => previousTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double? get incomeChangePercent =>
      prevIncome > 0 ? ((totalIncome - prevIncome) / prevIncome) * 100 : null;

  double? get expenseChangePercent => prevExpense > 0
      ? ((totalExpense - prevExpense) / prevExpense) * 100
      : null;

  double get expenseDifferenceFromPrev => totalExpense - prevExpense;

  // rank expense breakdown by category
  List<CategoryReportItem> get expenseBreakdown {
    final expenses = currentTransactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    if (expenses.isEmpty || totalExpense < 0) return [];

    final Map<String, List<TransactionModel>> grouped = {};

    for (final tx in expenses) {
      grouped.putIfAbsent(tx.categoryId, () => []).add(tx);
    }

    final items = grouped.entries.map((entry) {
      final list = entry.value;
      final first = list.first;
      final sum = list.fold(0.0, (sum, t) => sum + t.amount);
      return CategoryReportItem(
        categoryId: entry.key,
        categoryName: first.categoryName,
        iconCodePoint: first.categoryIconCode,
        colorValue: first.categoryColorValue,
        totalAmount: sum,
        transactionCount: list.length,
        percentage: (sum / totalExpense) * 100,
      );
    }).toList();

    items.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    return items;
  }

  String get previousPeriodLabel => period == ReportPeriod.monthly
      ? DateFormat('MMM').format(_previousDate)
      : DateFormat("yyyy").format(_previousDate);

  String get incomeComparisonLabel {
    if (totalIncome == 0) return "No income yet";
    if (prevIncome <= 0) {
      return period == ReportPeriod.monthly ? 'This month' : 'This year';
    }
    final pct = ((totalIncome - prevIncome) / prevIncome) * 100;
    final sign = pct >= 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(0)}% vs $previousPeriodLabel';
  }

  String get expenseComparisonLabel {
    if (totalExpense == 0) return 'No expenses yet';
    if (prevExpense <= 0) {
      return period == ReportPeriod.monthly ? 'This month' : 'This year';
    }
    final pct = ((totalExpense - prevExpense) / prevExpense) * 100;
    final sign = pct >= 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(0)}% vs $previousPeriodLabel';
  }

  ReportState copyWith({
    ReportPeriod? period,
    DateTime? selectedDate,
    List<TransactionModel>? allTransactions,
    int? Function()? selectedCategoryIndex,
  }) {
    return ReportState(
      period: period ?? this.period,
      selectedDate: selectedDate ?? this.selectedDate,
      allTransactions: allTransactions ?? this.allTransactions,
      selectedCategoryIndex: selectedCategoryIndex != null
          ? selectedCategoryIndex()
          : this.selectedCategoryIndex,
    );
  }

  @override
  List<Object?> get props => [
    period,
    selectedDate,
    allTransactions,
    selectedCategoryIndex,
  ];
}
