import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/services/transaction_service.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  final TransactionService _transactionService;
  final AuthService _authService;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<TransactionModel>>? _txSubscription;

  TransactionsCubit({
    required this._transactionService,
    required this._authService,
  }) : super(TransactionsInitial()) {
    _authSubscription = _authService.authStateChanges.listen((user) {
      if (user != null) {
        listenTransactions();
      } else {
        _txSubscription?.cancel();
        emit(TransactionsInitial());
      }
    });
  }

  void listenTransactions() {
    if (_authService.currentUser == null) {
      _txSubscription?.cancel();
      emit(TransactionsInitial());
      return;
    }
    emit(TransactionsLoading());
    _txSubscription?.cancel();
    _txSubscription = _transactionService.watchTransactions().listen(
      (transactions) {
        final now = DateTime.now();
        final currentMonth = state is TransactionsLoaded
            ? (state as TransactionsLoaded).selectedMonth
            : DateTime(now.year, now.month);

        final currentFilter = state is TransactionsLoaded
            ? (state as TransactionsLoaded).filterType
            : null;
        emit(
          TransactionsLoaded(
            allTransactions: transactions,
            selectedMonth: currentMonth,
            filterType: currentFilter,
          ),
        );
      },
      onError: (e) =>
          emit(TransactionError(e.toString().replaceFirst("Exception: ", ""))),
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

  Future<void> deleteTransaction(String id) async {
    try {
      await _transactionService.deleteTransaction(id);
    } catch (e) {
      emit(TransactionError(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  @override
  Future<void> close() {
    _txSubscription?.cancel();
    _authSubscription?.cancel();
    return super.close();
  }
}
