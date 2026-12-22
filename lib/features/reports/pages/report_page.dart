import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/reports/cubit/report_cubit.dart';
import 'package:money_mate/features/reports/cubit/report_state.dart';
import 'package:money_mate/features/reports/widgets/expense_donut_chart.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/widgets/segment_tab.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final txState = context.read<TransactionsCubit>().state;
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
        child: const _ReportView(),
      ),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView();

  String _localizeComparison(
    BuildContext context,
    ReportState state,
    bool isIncome,
  ) {
    final isMy = context.watch<LocaleCubit>().isMyanmar;
    if (!isMy) {
      return isIncome
          ? state.incomeComparisonLabel
          : state.expenseComparisonLabel;
    }

    if (isIncome) {
      if (state.totalIncome == 0) return 'ဝင်ငွေ မရှိသေးပါ';
      if (state.prevIncome <= 0) {
        return state.period == ReportPeriod.monthly ? 'ယခုလ' : 'ယခုနှစ်';
      }
      final pct =
          ((state.totalIncome - state.prevIncome) / state.prevIncome) * 100;
      final sign = pct >= 0 ? '+' : '';
      return '${state.previousPeriodLabel} နှင့်ယှဉ်လျှင် $sign${pct.toStringAsFixed(0)}%';
    } else {
      if (state.totalExpense == 0) return 'အသုံးစရိတ် မရှိသေးပါ';
      if (state.prevExpense <= 0) {
        return state.period == ReportPeriod.monthly ? 'ယခုလ' : 'ယခုနှစ်';
      }
      final pct =
          ((state.totalExpense - state.prevExpense) / state.prevExpense) * 100;
      final sign = pct >= 0 ? '+' : '';
      return '${state.previousPeriodLabel} နှင့်ယှဉ်လျှင် $sign${pct.toStringAsFixed(0)}%';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat("#,##0.##");
    final isMy = context.watch<LocaleCubit>().isMyanmar;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ReportCubit, ReportState>(
          builder: (context, state) {
            final breakdown = state.expenseBreakdown;

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          context.tr('financial_reports'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: .bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('reports_subtitle'),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Period Selector Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: .all(14),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: .circular(20),
                        border: Border.all(color: context.borderColor),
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
                                icon: const Icon(Icons.chevron_left),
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
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                onPressed: () {
                                  context.read<ReportCubit>().nextPeriod();
                                },
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: .all(4),
                            decoration: BoxDecoration(
                              color: context.subtleSurface,
                              borderRadius: .circular(25),
                              border: Border.all(color: context.borderColor),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SegmentTab(
                                    label: context.tr('monthly'),
                                    isSelected:
                                        state.period == ReportPeriod.monthly,
                                    onTap: () => context
                                        .read<ReportCubit>()
                                        .setPeriod(ReportPeriod.monthly),
                                  ),
                                ),
                                Expanded(
                                  child: SegmentTab(
                                    label: context.tr('yearly'),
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
                          title: context.tr('total_income'),
                          amount: currencyFormat.format(state.totalIncome),
                          amountColor: context.incomeAccent,
                          badgeIcon: Icons.south,
                          badgeBg: context.incomeBg,
                          badgeColor: context.incomeAccent,
                          subtitleBadge: _localizeComparison(
                            context,
                            state,
                            true,
                          ),
                        ),
                        _ReportMetricCard(
                          title: context.tr('total_expense'),
                          amount: currencyFormat.format(state.totalExpense),
                          amountColor: context.expenseAccent,
                          badgeIcon: Icons.north,
                          badgeBg: context.expenseBg,
                          badgeColor: context.expenseAccent,
                          subtitleBadge: _localizeComparison(
                            context,
                            state,
                            false,
                          ),
                        ),
                        _ReportMetricCard(
                          title: context.tr('net_savings'),
                          amount: currencyFormat.format(state.netSaving),
                          amountColor: context.textPrimary,
                          badgeIcon: Icons.savings_outlined,
                          badgeBg: context.subtleSurface,
                          badgeColor: context.textPrimary,
                          subtitleBadge: state.totalIncome > 0
                              ? (isMy
                                    ? '${state.savingsRate.toStringAsFixed(0)}% စုဆောင်းနိုင်ခဲ့သည်'
                                    : '${state.savingsRate.toStringAsFixed(0)}% saved')
                              : (isMy
                                    ? 'ဝင်ငွေ မှတ်တမ်းမရှိသေးပါ'
                                    : 'No income recorded'),
                          highlightBadge: state.netSaving > 0,
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Health Insight Banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .symmetric(horizontal: 16),
                    child: Container(
                      padding: .all(16),
                      decoration: BoxDecoration(
                        color: context.isDark
                            ? const Color(0xFF064E3B).withValues(alpha: 0.4)
                            : const Color(0xFFD1FAE5).withValues(alpha: 0.65),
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
                                Text(
                                  '${context.tr('health_insight')} •',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: .bold,
                                    color: context.isDark
                                        ? const Color(0xFFA7F3D0)
                                        : const Color(0xFF064E3B),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _buildInsightMessage(
                                    state,
                                    currencyFormat,
                                    isMy: isMy,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: context.isDark
                                        ? const Color(0xFFA7F3D0)
                                        : const Color(0xFF064E3B),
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

                // Expense Category Breakdown
                if (breakdown.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        padding: .all(18),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: .circular(20),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: .spaceBetween,
                              crossAxisAlignment: .start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: .start,
                                    children: [
                                      Text(
                                        context.tr('expense_breakdown'),
                                        style: TextStyle(
                                          fontWeight: .bold,
                                          fontSize: 16,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        context.tr('tap_segments_hint'),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: context.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: .symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.subtleSurface,
                                    borderRadius: .circular(12),
                                  ),
                                  child: Text(
                                    isMy
                                        ? "အမျိုးအစား ${breakdown.length} ခု"
                                        : "${breakdown.length} categories",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: .bold,
                                      color: context.textSecondary,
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

                // Category Details Ranked List
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    child: Container(
                      padding: .all(18),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: .circular(20),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(
                                context.tr('category_details'),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: .bold,
                                  color: context.textPrimary,
                                ),
                              ),
                              Text(
                                context.tr('ranked_by_volume'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (breakdown.isEmpty)
                            Padding(
                              padding: .symmetric(vertical: 20),
                              child: Text(
                                context.tr('no_expenses_period'),
                                style: TextStyle(color: context.textSecondary),
                              ),
                            )
                          else
                            ListView.separated(
                              padding: .zero,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              separatorBuilder: (_, __) =>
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
                                                    context.trCategory(
                                                      item.categoryId,
                                                      item.categoryName,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: .w600,
                                                      color:
                                                          context.textPrimary,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${currencyFormat.format(item.totalAmount)} ks',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: .bold,
                                                      color:
                                                          context.textPrimary,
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
                                                    isMy
                                                        ? 'ငွေစာရင်း ${item.transactionCount} ခု'
                                                        : '${item.transactionCount} ${item.transactionCount == 1 ? 'transaction' : 'transactions'}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          context.textSecondary,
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
                                                      context.borderColor,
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

String _buildInsightMessage(
  ReportState state,
  NumberFormat format, {
  required bool isMy,
}) {
  if (state.totalIncome == 0 && state.totalExpense == 0) {
    return isMy
        ? 'သင့်ဝင်ငွေနှင့် အသုံးစရိတ်များကို ထည့်သွင်းပြီး ငွေကြေးသုံးသပ်ချက်များကို ကြည့်ရှုပါ။'
        : 'Record your income and expenses to unlock personalized saving insights.';
  }
  if (state.netSaving > 0) {
    final diff = state.expenseDifferenceFromPrev;
    final pct = state.savingsRate.toStringAsFixed(0);
    if (isMy) {
      final comparison = (state.prevExpense > 0 && diff < 0)
          ? ' ယခင်ကာလထက် ${format.format(diff.abs())} ks လျှော့ချသုံးစွဲနိုင်ခဲ့ပါသည်။'
          : '';
      return 'ကောင်းမွန်ပါသည်! ဤကာလအတွင်း သင့်ဝင်ငွေ၏ $pct% ကို စုဆောင်းနိုင်ခဲ့ပါသည်။$comparison';
    }
    final comparison = (state.prevExpense > 0 && diff < 0)
        ? ' Your spending is ${format.format(diff.abs())} ks below last period.'
        : '';
    return 'Great job! You have saved $pct% of your income this period.$comparison';
  }
  return isMy
      ? 'ဤကာလတွင် သင့်အသုံးစရိတ်သည် ဝင်ငွေထက် ကျော်လွန်နေပါသည်။ အောက်ပါ အသုံးစရိတ်အများဆုံး အမျိုးအစားများကို ပြန်လည်စစ်ဆေးပါ။'
      : 'Your expenses exceeded your income this period. Review your top spending categories below to adjust your budget.';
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
        color: context.cardBg,
        borderRadius: .circular(18),
        border: Border.all(color: context.borderColor),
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
                  color: context.textPrimary,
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
                      ? context.incomeBg
                      : context.subtleSurface,
                  borderRadius: .circular(8),
                ),
                child: Text(
                  subtitleBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: .w600,
                    color: highlightBadge
                        ? context.incomeAccent
                        : context.textSecondary,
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
