import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/reports/cubit/report_cubit.dart';
import 'package:money_mate/features/reports/cubit/report_state.dart';
import 'package:money_mate/features/reports/expense_donut_chart.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/models/transaction_model.dart';

class ReportPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final txState = context.watch<TransactionsCubit>().state;
    final List<TransactionModel> initialTxs = txState is TransactionsLoaded
        ? txState.allTransactions
        : const [];
    return BlocProvider(
      create: (_) => ReportCubit(initialTransactions: initialTxs),
      child: BlocListener<TransactionsCubit, TransactionsState>(
        listener: (context, state) {
          if (state is TransactionsLoaded) {
            context.read<ReportCubit>().syncTransaction(state.allTransactions);
          }
        },
        child: _ReportView(),
      ),
    );
  }
}

class _ReportView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat("#,##0.##");

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ReportCubit, ReportState>(
          builder: (context, state) {
            final breakdown = state.expenseBreakdown;
            final prevMonthLabel = DateFormat("MMM").format(
              DateTime(state.selectedDate.year, state.selectedDate.month - 1),
            );

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                'Financial Reports',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: .bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Understand your spending habits & monthly flow',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: .circular(12),
                            border: .all(color: Colors.grey.shade200),
                          ),
                          child: IconButton(
                            onPressed: () {},
                            icon: Icon(
                              size: 20,
                              Icons.download,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Peroid selector card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      padding: .all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: .circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  context.read<ReportCubit>().previousPeriod();
                                },
                                icon: Icon(Icons.chevron_left),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 17,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    state.period == ReportPeriod.monthly
                                        ? DateFormat("MMMM yyyy")
                                              .format(state.selectedDate)
                                        : DateFormat("yyyy")
                                              .format(state.selectedDate),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: .bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                onPressed: () {
                                  context.read<ReportCubit>().nextPeriod();
                                },
                                icon: Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: .all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: .circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _PeriodPill(
                                    label: 'Monthly',
                                    isSelected:
                                        state.period == ReportPeriod.monthly,
                                    onTap: () => context
                                        .read<ReportCubit>()
                                        .setPeriod(ReportPeriod.monthly),
                                  ),
                                ),
                                Expanded(
                                  child: _PeriodPill(
                                    label: 'Yearly',
                                    isSelected:
                                        state.period == ReportPeriod.yearly,
                                    onTap: () => context
                                        .read<ReportCubit>()
                                        .setPeriod(ReportPeriod.yearly),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Stacked Metric Cards (Total Income, Total Expenses, Net Savings)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      spacing: 12,
                      children: [
                        _ReportMetricCard(
                          title: 'TOTAL INCOME',
                          amount: currencyFormat.format(state.totalIncome),
                          amountColor: const Color(0xFF059669),
                          badgeIcon: Icons.south,
                          badgeBg: const Color(0xFFECFDF5),
                          badgeColor: const Color(0xFF059669),
                          subtitleBadge: state.incomeComparisonLabel,
                        ),
                        _ReportMetricCard(
                          title: 'TOTAL EXPENSE',
                          amount: currencyFormat.format(state.totalExpense),
                          amountColor: const Color(0xFFDC2626),
                          badgeIcon: Icons.north,
                          badgeBg: const Color(0xFFFEF2F2),
                          badgeColor: const Color(0xFFDC2626),
                          subtitleBadge: state.expenseComparisonLabel,
                        ),

                        _ReportMetricCard(
                          title: 'NET SAVINGS',
                          amount: currencyFormat.format(state.netSaving),
                          amountColor: const Color(0xFF0F172A),
                          badgeIcon: Icons.savings_outlined,
                          badgeBg: const Color(0xFFECFDF5),
                          badgeColor: const Color(0xFF0F172A),
                          subtitleBadge: state.totalIncome > 0
                              ? '${state.savingsRate.toStringAsFixed(0)}% saved'
                              : 'No income recorded',
                          highlightBadge: state.netSaving > 0,
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Health insight banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .symmetric(horizontal: 16),
                    child: Container(
                      padding: .all(16),

                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5).withValues(alpha: 0.65),
                        borderRadius: .circular(18),
                      ),
                      child: Row(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            padding: .all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: .circle,
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                const Text(
                                  'HEALTH INSIGHT •',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: .bold,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _buildInsightMessage(state, currencyFormat),
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: Color(0xFF064E3B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Expense category breakdown
                if (breakdown.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        padding: .all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: .circular(20),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: .spaceBetween,
                              crossAxisAlignment: .start,
                              children: [
                                Column(
                                  crossAxisAlignment: .start,
                                  children: [
                                    Text(
                                      'Expense Breakdown',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 16,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tap segments or categories to inspect',
                                      style: TextStyle(
                                        fontWeight: .bold,
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: .symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: .circular(12),
                                  ),
                                  child: Text(
                                    "${breakdown.length} categories",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: .bold,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ExpenseDonutChart(
                              selectedIndex: state.selectedCategoryIndex,
                              items: breakdown,
                              totalSpent: state.totalExpense,
                              onSegmentTap: (index) => context
                                  .read<ReportCubit>()
                                  .toggleCategorySelection(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Category details ranked list
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    child: Container(
                      padding: .all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: .circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(
                                'Category Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: .bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Ranked by volume',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (breakdown.isEmpty)
                            Padding(
                              padding: .symmetric(vertical: 20),
                              child: Text(
                                'No expenses recorded for this period',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 16),
                              itemCount: breakdown.length,
                              itemBuilder: (context, index) {
                                final item = breakdown[index];
                                final isSelected =
                                    state.selectedCategoryIndex == index;

                                return InkWell(
                                  borderRadius: .circular(12),
                                  onTap: () {
                                    context
                                        .read<ReportCubit>()
                                        .toggleCategorySelection(index);
                                  },
                                  child: Container(
                                    padding: .all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? item.color.withValues(alpha: 0.08)
                                          : Colors.transparent,
                                      borderRadius: .circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Color(item.colorValue)
                                                .withValues(alpha: 0.14),
                                            borderRadius: .circular(12),
                                          ),
                                          child: Icon(
                                            item.icon,
                                            color: item.color,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: .start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    .spaceBetween,
                                                children: [
                                                  Text(
                                                    item.categoryName,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: .w600,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${currencyFormat.format(item.totalAmount)} ks',
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: .bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 3),

                                              Row(
                                                mainAxisAlignment:
                                                    .spaceBetween,
                                                children: [
                                                  Text(
                                                    '${item.transactionCount} ${item.transactionCount == 1 ? 'transaction' : "transactions"}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          AppColors.textMuted,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${item.percentage.toStringAsFixed(0)}%',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: .bold,
                                                      color: item.color,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              ClipRRect(
                                                borderRadius: .circular(6),
                                                child: LinearProgressIndicator(
                                                  value: (item.percentage / 100)
                                                      .clamp(0.0, 1.0),
                                                  minHeight: 5,
                                                  backgroundColor:
                                                      Colors.grey.shade200,
                                                  valueColor:
                                                      AlwaysStoppedAnimation(
                                                        item.color,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          const SizedBox(height: 20),

                          // View Detailed Transaction Audit Button
                          // SizedBox(
                          //   width: double.infinity,
                          //   child: ElevatedButton(
                          //     onPressed: () => context.go("/transactions"),
                          //     style: ElevatedButton.styleFrom(
                          //       backgroundColor: const Color(0xFFD1FAE5),
                          //       foregroundColor: const Color(0xFF065F46),
                          //       elevation: 0,
                          //       padding: .symmetric(vertical: 14),
                          //       shape: RoundedRectangleBorder(
                          //         borderRadius: .circular(14),
                          //       ),
                          //     ),
                          //     child: Row(
                          //       mainAxisAlignment: .center,
                          //       children: [
                          //         Text(
                          //           "View Detailed Transaction Audit",
                          //           style: TextStyle(
                          //             fontSize: 13,
                          //             fontWeight: .bold,
                          //           ),
                          //         ),
                          //         const SizedBox(width: 6),
                          //         Icon(Icons.arrow_forward, size: 16),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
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

String _buildInsightMessage(ReportState state, NumberFormat format) {
  if (state.totalIncome == 0 && state.totalExpense == 0) {
    return "Record your income and expense to unlock personalized saving insights.";
  }
  if (state.netSaving > 0) {
    final diff = state.expenseDifferenceFromPrev;
    final comparison = (state.prevExpense > 0 && diff < 0)
        ? 'Your spending is ${format.format(diff.abs())} ks below last period'
        : '';
    return 'Great job! You have saved ${state.savingsRate.toStringAsFixed(0)}% of your income this period.$comparison';
  }
  return 'Your expenses exceeded your income this period. Review your top spending categories below to adjust your badget';
}

class _ReportMetricCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color amountColor;
  final IconData badgeIcon;
  final Color badgeBg;
  final Color badgeColor;
  final String subtitleBadge;
  final bool highlightBadge;

  const new({
    required this.title,
    required this.amount,
    required this.amountColor,
    required this.badgeIcon,
    required this.badgeBg,
    required this.badgeColor,
    required this.subtitleBadge,
    this.highlightBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(18),
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        crossAxisAlignment: .start,
        children: [
          Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: .bold,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'MMK',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: .w600,
                  color: amountColor,
                ),
              ),
              Text(
                "$amount ks",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: .bold,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: .symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: highlightBadge
                      ? const Color(0xFFD1FAE5)
                      : const Color(0xFFF1F5F9),
                  borderRadius: .circular(8),
                ),
                child: Text(
                  subtitleBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: .w600,
                    color: highlightBadge
                        ? const Color(0xFF065F46)
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          Container(
            padding: .all(8),
            decoration: BoxDecoration(color: badgeBg, shape: .circle),
            child: Icon(badgeIcon, size: 16, color: badgeColor),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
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
        padding: .symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: .circular(11),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: .center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? .bold : .w500,
            color: isSelected ? AppColors.primary : Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
