import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/services/transaction_service.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  final TransactionService _transactionService;
  StreamSubscription<List<TransactionModel>>? _subscription;

  TransactionsCubit(this._transactionService) : super(TransactionsInitial());

  void listenTransactions() {
    emit(TransactionsLoading());

    _subscription?.cancel();
    _subscription = _transactionService.watchTransactions().listen(
      (transactions) {
        final now = DateTime.now();
        final currentMonth = state is TransactionsLoaded
            ? (state as TransactionsLoaded).selectedMonth
            : DateTime(now.year, now.month);

        final currentFilter = state is TransactionsLoaded
            ? (state as TransactionsLoaded).filterType
            : null;

        print("Total from DB: ${transactions.length}");
        emit(
          TransactionsLoaded(
            allTransactions: transactions,
            selectedMonth: currentMonth,
            filterType: currentFilter,
          ),
        );
      },
      onError: (e) =>
          emit(TransactionError(e.toString().replaceFirst("Exeption: ", ""))),
    );
  }

  void setFilter(TransactionType? type) {
    final current = state;
    if (current is TransactionsLoaded) {
      emit(current.copyWith(filterType: () => type));
    }
  }

  void previousMonth() {
    final current = state;
    if (current is TransactionsLoaded) {
      final prev = DateTime(
        current.selectedMonth.year,
        current.selectedMonth.month - 1,
      );
      emit(current.copyWith(selectedMonth: prev));
    }
  }

  void nextMonth() {
    final current = state;
    if (current is TransactionsLoaded) {
      final next = DateTime(
        current.selectedMonth.year,
        current.selectedMonth.month + 1,
      );
      emit(current.copyWith(selectedMonth: next));
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _transactionService.updateTransaction(transaction);
    } catch (e) {
      emit(TransactionError(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    try {
      await _transactionService.deleteTransaction(transaction);
    } catch (e) {
      emit(TransactionError(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
