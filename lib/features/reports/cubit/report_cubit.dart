import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/features/reports/cubit/report_state.dart';
import 'package:money_mate/models/transaction_model.dart';

class ReportCubit extends Cubit<ReportState> {
  new({List<TransactionModel> initialTransactions = const []})
    : super(
        ReportState(
          period: ReportPeriod.monthly,
          selectedDate: DateTime.now(),
          allTransactions: initialTransactions,
        ),
      );

  void syncTransaction(List<TransactionModel> transactions) {
    emit(state..copyWith(allTransactions: transactions));
  }

  void setPeriod(ReportPeriod period) {
    if (state.period == period) return;
    emit(state.copyWith(period: period, selectedCategoryIndex: () => null));
  }

  void previousPeriod() {
    final prev = state.period == ReportPeriod.monthly
        ? DateTime(state.selectedDate.year, state.selectedDate.month - 1)
        : DateTime(state.selectedDate.year - 1);
    emit(state.copyWith(selectedDate: prev, selectedCategoryIndex: () => null));
  }

  void nextPeriod() {
    final next = state.period == ReportPeriod.monthly
        ? DateTime(state.selectedDate.year, state.selectedDate.month + 1)
        : DateTime(state.selectedDate.year + 1);
    emit(state.copyWith(selectedDate: next, selectedCategoryIndex: () => null));
  }

  void toggleCategorySelection(int index) {
    final current = state.selectedCategoryIndex;
    emit(
      state.copyWith(
        selectedCategoryIndex: () => current == index ? null : index,
      ),
    );
  }
}
