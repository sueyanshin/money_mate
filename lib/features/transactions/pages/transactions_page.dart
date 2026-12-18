import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/features/transactions/widgets/transaction_detail_sheet.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/widgets/empty_view.dart';
import 'package:money_mate/widgets/error_view.dart';
import 'package:money_mate/widgets/loading_view.dart';
import 'package:money_mate/widgets/segment_tab.dart';
import 'package:money_mate/widgets/transaction_row.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  String _formatDateHeader(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final formatted = DateFormat("MMM d, yyyy").format(date).toUpperCase();

    if (date == today) return "${context.tr('today')} $formatted";
    if (date == yesterday) return "${context.tr('yesterday')} $formatted";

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
              return const LoadingView();
            }
            if (state is TransactionError) {
              return ErrorView(errorMessage: state.message);
            }

            final loaded = state as TransactionsLoaded;
            final groupedMap = loaded.groupedByDate;
            final dateKeys = groupedMap.keys.toList();

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          context.tr('transactions_title'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: .bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('transactions_subtitle'),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Month Selector + Total In / Out Summary Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .symmetric(horizontal: 16),
                    child: Container(
                      padding: .all(16),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: .circular(20),
                        border: Border.all(color: context.borderColor),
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
                          // Month Switcher
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  context
                                      .read<TransactionsCubit>()
                                      .previousMonth();
                                },
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                    color: context.textPrimary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat("MMM yyyy")
                                        .format(loaded.selectedMonth),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: .bold,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                onPressed: () {
                                  context.read<TransactionsCubit>().nextMonth();
                                },
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Total In & Out Cards
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryBox(
                                  label: context.tr('total_in'),
                                  icon: Icons.south,
                                  amountText:
                                      "+ MMK\n${currencyFormat.format(loaded.monthlyTotalIn)}",
                                  bgColor: context.incomeBg,
                                  accentColor: context.incomeAccent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryBox(
                                  label: context.tr('total_out'),
                                  icon: Icons.north,
                                  amountText:
                                      "- MMK\n${currencyFormat.format(loaded.monthlyTotalOut)}",
                                  bgColor: context.expenseBg,
                                  accentColor: context.expenseAccent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Segmented Filter Tabs
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .fromLTRB(16, 18, 16, 10),
                    child: Container(
                      padding: const .all(4),
                      decoration: BoxDecoration(
                        color: context.subtleSurface,
                        borderRadius: .circular(25),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SegmentTab(
                              label:
                                  "${context.tr('filter_all')} (${loaded.allCount})",
                              isSelected: loaded.filterType == null,
                              onTap: () => context
                                  .read<TransactionsCubit>()
                                  .setFilter(null),
                            ),
                          ),
                          Expanded(
                            child: SegmentTab(
                              label:
                                  "${context.tr('filter_income')} (${loaded.incomeCount})",
                              isSelected:
                                  loaded.filterType == TransactionType.income,
                              onTap: () => context
                                  .read<TransactionsCubit>()
                                  .setFilter(TransactionType.income),
                            ),
                          ),
                          Expanded(
                            child: SegmentTab(
                              label:
                                  "${context.tr('filter_expense')} (${loaded.expenseCount})",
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

                // Hint Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(16, 4, 16, 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.touch_app_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            context.tr('tap_hint'),
                            style: TextStyle(
                              fontSize: 11,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('sorted_newest'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: .w500,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Empty State or Grouped Transaction List
                if (dateKeys.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: EmptyView(
                        message:
                            "${context.tr('no_transactions_in')} ${DateFormat("MMMM yyyy").format(loaded.selectedMonth)}",
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    sliver: SliverList.separated(
                      itemCount: dateKeys.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final date = dateKeys[index];
                        final dayTransactions = groupedMap[date]!;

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
                            // Day Section Header + Daily Net Total
                            Padding(
                              padding: .only(bottom: 8),
                              child: Row(
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Text(
                                    _formatDateHeader(context, date),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: .bold,
                                      letterSpacing: 0.3,
                                      color: context.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '${isNetPositive ? '+' : '-'} ${currencyFormat.format(dayNet.abs())} ks',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: .bold,
                                      color: isNetPositive
                                          ? context.incomeAccent
                                          : context.expenseAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Grouped Card for all transactions on this date
                            Container(
                              decoration: BoxDecoration(
                                color: context.cardBg,
                                borderRadius: .circular(18),
                                border: Border.all(color: context.borderColor),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListView.separated(
                                padding: .zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  indent: 68,
                                  endIndent: 16,
                                  color: context.borderColor,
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

  const _SummaryBox({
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
