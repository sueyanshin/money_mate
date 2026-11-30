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
    print("selected month: ${selectedMonth.month}");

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
      final dateKey = DateTime(
        tx.dateTime.year,
        tx.dateTime.month,
        tx.dateTime.day,
      );
      grouped.putIfAbsent(dateKey, () => []).add(tx);
    }
    return grouped;
  }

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
