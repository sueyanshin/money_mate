import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/transactions/cubit/transaction_detail_sheet.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/widgets/empty_view.dart';
import 'package:money_mate/widgets/error_view.dart';
import 'package:money_mate/widgets/loading_view.dart';
import 'package:money_mate/widgets/transaction_row.dart';

class TranscationsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<TransactionsCubit>()..listenTransactions(),
      child: _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatelessWidget {
  const new();

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final formatted = DateFormat("MMM d, yyyy").format(date).toUpperCase();

    if (date == today) return "TODAY, $formatted";
    if (date == yesterday) return "YESTERDAY, $formatted";

    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0.##');

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TransactionsCubit, TransactionsState>(
          builder: (context, state) {
            if (state is TransactionsLoading || state is TransactionsInitial) {
              return LoadingView();
            }
            if (state is TransactionError) {
              ErrorView(errorMessage: state.message);
            }

            final loaded = state as TransactionsLoaded;
            final groupedMap = loaded.groupedByDate;
            final dateKeys = groupedMap.keys.toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'Transactions',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: .bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Track where money goes",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Month selector + total in / out summary card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .symmetric(horizontal: 16),
                    child: Container(
                      padding: .all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: .circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Month switcher
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  context
                                      .read<TransactionsCubit>()
                                      .previousMonth();
                                },
                                icon: Icon(Icons.chevron_left),
                              ),

                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat("MMM yyyy")
                                        .format(loaded.selectedMonth),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: .bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),

                              IconButton(
                                onPressed: () {
                                  context.read<TransactionsCubit>().nextMonth();
                                },
                                icon: Icon(Icons.chevron_right),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Total In & Out card
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryBox(
                                  label: 'TOTAL IN',
                                  icon: Icons.south,
                                  amountText:
                                      "+ MMK\n${currencyFormat.format(loaded.monthlyTotalIn)}",
                                  bgColor: const Color(0xFFECFDF5),
                                  accentColor: const Color(0xFF059669),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryBox(
                                  label: "TOTAL OUT",
                                  icon: Icons.north,
                                  amountText:
                                      "- MMK\n${currencyFormat.format(loaded.monthlyTotalOut)}",
                                  bgColor: const Color(0xFFFEF2F2),
                                  accentColor: const Color(0xFFDC2626),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Filter
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .fromLTRB(16, 18, 16, 10),
                    child: Container(
                      padding: const .all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                        borderRadius: .circular(25),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SegmentTab(
                              label: "All (${loaded.allCount})",
                              isSelected: loaded.filterType == null,
                              onTap: () => context
                                  .read<TransactionsCubit>()
                                  .setFilter(null),
                            ),
                          ),
                          Expanded(
                            child: _SegmentTab(
                              label: "Income (${loaded.incomeCount})",
                              isSelected:
                                  loaded.filterType == TransactionType.income,
                              onTap: () => context
                                  .read<TransactionsCubit>()
                                  .setFilter(TransactionType.income),
                            ),
                          ),

                          Expanded(
                            child: _SegmentTab(
                              label: "Expense (${loaded.expenseCount})",
                              isSelected:
                                  loaded.filterType == TransactionType.expense,
                              onTap: () => context
                                  .read<TransactionsCubit>()
                                  .setFilter(TransactionType.expense),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Hint
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(16, 4, 16, 4),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Icon(
                          Icons.touch_app_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Tap transaction to edit or view details",
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),

                        Text(
                          'Sorted by Newest',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: .w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Empty state or group transaction list
                if (dateKeys.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: EmptyView(
                        message:
                            "No transactions in ${DateFormat("MMMM yyyy").format(loaded.selectedMonth)}",
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    sliver: SliverList.separated(
                      itemCount: dateKeys.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final date = dateKeys[index];
                        final dayTransactions = groupedMap[date]!;

                        // calculate net total (+ or -)
                        final dayNet = dayTransactions.fold(
                          0.0,
                          (sum, tx) => tx.type == TransactionType.income
                              ? sum + tx.amount
                              : sum - tx.amount,
                        );

                        final isNetPositive = dayNet >= 0;
                        return Column(
                          crossAxisAlignment: .start,
                          children: [
                            //Day Section Header + Daily net total
                            Padding(
                              padding: .only(bottom: 8),
                              child: Row(
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Text(
                                    _formatDateHeader(date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: .bold,
                                      color: Color(0xFF64748B),
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  Text(
                                    '${isNetPositive ? '+' : '-'} MMK ${currencyFormat.format(dayNet.abs())}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: .bold,
                                      color: isNetPositive
                                          ? AppColors.success
                                          : AppColors.expense,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Grouped White Card for all transactions on this date
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: .circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                separatorBuilder: (_, _) => Divider(
                                  height: 1,
                                  indent: 68,
                                  endIndent: 16,
                                  color: Colors.grey.shade100,
                                ),
                                itemCount: dayTransactions.length,
                                itemBuilder: (context, txIndex) {
                                  final tx = dayTransactions[txIndex];
                                  return TransactionRow(
                                    transaction: tx,
                                    currencyFormat: currencyFormat,
                                    onTap: () => TransactionDetailSheet.show(
                                      context,
                                      tx,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final IconData icon;
  final String amountText;
  final Color bgColor;
  final Color accentColor;

  const new({
    required this.label,
    required this.icon,
    required this.amountText,
    required this.bgColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(14),
      decoration: BoxDecoration(borderRadius: .circular(16), color: bgColor),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: accentColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: .bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            amountText,
            style: TextStyle(
              fontSize: 16,
              fontWeight: .bold,
              height: 1.25,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const new({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: .symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: .circular(22),
        ),
        alignment: .center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: .bold,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

class _GroupTransactionRow extends StatelessWidget {
  final TransactionModel transaction;
  final NumberFormat currencyFormat;
  final VoidCallback onTap;

  const new({
    required this.transaction,
    required this.currencyFormat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == TransactionType.expense;
    final badgeColor = Color(transaction.categoryColorValue);

    return InkWell(
      onTap: onTap,
      borderRadius: .circular(18),
      child: Padding(
        padding: .symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: .circular(12),
              ),
              child: Icon(
                IconData(
                  // ignore: non_const_argument_for_const_parameter
                  transaction.categoryIconCode,
                  fontFamily: 'MaterialIcons',
                ),
                color: badgeColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // title & note
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontWeight: .w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 5),

                  Row(
                    children: [
                      // soft tinted category chip
                      Container(
                        padding: .symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: .circular(6),
                        ),
                        child: Text(
                          transaction.categoryName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: .w600,
                            color: badgeColor,
                          ),
                        ),
                      ),

                      if (transaction.note != null &&
                          transaction.note!.isNotEmpty) ...[
                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            transaction.note.toString(),
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // (right) amount and time
            Column(
              crossAxisAlignment: .end,
              children: [
                Text(
                  "${isExpense ? '-' : '+'} MMK ${currencyFormat.format(transaction.amount)}",

                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: .bold,
                    color: isExpense ? AppColors.expense : AppColors.success,
                  ),
                ),

                const SizedBox(height: 4),
                Text(
                  DateFormat('h:mm a').format(transaction.dateTime),
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
