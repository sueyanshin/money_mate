import 'package:equatable/equatable.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';

abstract class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

class TransactionsInitial extends TransactionsState {}

class TransactionsLoading extends TransactionsState {}

class TransactionsLoaded extends TransactionsState {
  final List<TransactionModel> allTransactions;
  final DateTime selectedMonth;
  final TransactionType? filterType;

  const new({
    required this.allTransactions,
    required this.selectedMonth,
    this.filterType,
  });

  // filter by selected month
  List<TransactionModel> get monthlyTransactions {
    return allTransactions.where((t) {
      final localDate = t.dateTime.toLocal();

      return localDate.year == selectedMonth.year &&
          localDate.month == selectedMonth.month;
    }).toList();
  }

  // counts for the segmented filter tabs
  int get allCount => monthlyTransactions.length;

  int get incomeCount =>
      monthlyTransactions.where((t) => t.type == TransactionType.income).length;

  int get expenseCount => monthlyTransactions
      .where((t) => t.type == TransactionType.expense)
      .length;

  // Monthly total in & out
  double get monthlyTotalIn => monthlyTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthlyTotalOut => monthlyTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  // Filter by selectedMonth and filterType
  List<TransactionModel> get filteredTransactions {
    if (filterType == null) return monthlyTransactions;
    return monthlyTransactions.where((t) => t.type == filterType).toList();
  }

  // Group transactions by date
  Map<DateTime, List<TransactionModel>> get groupedByDate {
    final Map<DateTime, List<TransactionModel>> grouped = {};
    for (final tx in filteredTransactions) {
      final localDate = tx.dateTime.toLocal();
      final dateKey = DateTime(localDate.year, localDate.month, localDate.day);
      grouped.putIfAbsent(dateKey, () => []).add(tx);
    }
    return grouped;
  }

  // NET balance across all transactions
  double get totalBalance => allTransactions.fold<double>(
    0.0,
    (sum, tx) =>
        tx.type == TransactionType.income ? sum + tx.amount : sum - tx.amount,
  );

  /// Calender month's income & expense
  double get currentMonthIncome {
    final now = DateTime.now();
    return allTransactions
        .where((t) {
          final localDate = t.dateTime.toLocal();
          return t.type == TransactionType.income &&
              localDate.year == now.year &&
              localDate.month == now.month;
        })
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Calender month's income & expense
  double get currentMonthExpense {
    final now = DateTime.now();
    return allTransactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              t.dateTime.year == now.year &&
              t.dateTime.month == now.month,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Latest 5 transactions across all dates
  List<TransactionModel> get recentTransactions =>
      allTransactions.take(5).toList();

  TransactionsLoaded copyWith({
    List<TransactionModel>? allTransactions,
    DateTime? selectedMonth,
    TransactionType? Function()? filterType,
  }) {
    return TransactionsLoaded(
      allTransactions: allTransactions ?? this.allTransactions,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      filterType: filterType != null ? filterType() : this.filterType,
    );
  }

  @override
  List<Object?> get props => [allTransactions, selectedMonth, filterType];
}

class TransactionError extends TransactionsState {
  final String message;
  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}
