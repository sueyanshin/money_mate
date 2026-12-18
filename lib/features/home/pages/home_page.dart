import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/profile/cubit/profile_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_state.dart';
import 'package:money_mate/features/transactions/widgets/transaction_detail_sheet.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/widgets/empty_view.dart';
import 'package:money_mate/widgets/error_view.dart';
import 'package:money_mate/widgets/loading_view.dart';
import 'package:money_mate/widgets/transaction_row.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  String _getGreetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'greeting_morning';
    if (hour < 17) return 'greeting_afternoon';
    return 'greeting_evening';
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0.##');
    final profileUser = context.select((ProfileCubit c) => c.state.user);
    final authUser = sl<AuthService>().currentUser;
    final displayName = (profileUser?.fullName.isNotEmpty == true)
        ? profileUser!.fullName
        : (authUser?.displayName?.isNotEmpty == true
              ? authUser!.displayName
              : authUser?.email?.split('@').first ?? "MoneyMate User");

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset("assets/images/money-mate.png", width: 38),
            const SizedBox(width: 12),
            const Text("Money Mate"),
          ],
        ),
      ),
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
            final recent = loaded.recentTransactions;

            return CustomScrollView(
              slivers: [
                // Top Greeting Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          "${context.tr(_getGreetingKey())}, $displayName",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: .bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('financial_overview'),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Hero Balance Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: .all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: context.isDark
                              ? [
                                  const Color(0xFF059669),
                                  const Color(0xFF065F46),
                                ]
                              : [
                                  AppColors.primary,
                                  AppColors.primary.withValues(alpha: 0.85),
                                ],
                          begin: .topLeft,
                          end: .bottomRight,
                        ),
                        borderRadius: .circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: .center,
                        children: [
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(
                                context.tr('total_balance'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: .w500,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: .symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: .circular(20),
                                ),
                                child: Text(
                                  DateFormat('MMMM yyyy')
                                      .format(DateTime.now()),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: .w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: .scaleDown,
                            child: Text(
                              '${currencyFormat.format(loaded.totalBalance)} ks',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: .bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Monthly Income & Expense Row inside Hero Card
                          Container(
                            padding: .all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: .circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _HeroStatItem(
                                    label: context.tr('income_this_month'),
                                    amount:
                                        '${currencyFormat.format(loaded.currentMonthIncome)} ks',
                                    icon: Icons.arrow_downward_outlined,
                                    iconBgColor: const Color(0xFFECFDF5),
                                    iconColor: const Color(0xFF059669),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 36,
                                  margin: .symmetric(horizontal: 10),
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                                Expanded(
                                  child: _HeroStatItem(
                                    label: context.tr('expense_this_month'),
                                    amount:
                                        "${currencyFormat.format(loaded.currentMonthExpense)} ks",
                                    icon: Icons.arrow_upward_outlined,
                                    iconBgColor: const Color(0xFFFEF2F2),
                                    iconColor: const Color(0xFFDC2626),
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

                // Recent Transaction Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Text(
                          context.tr('recent_transactions'),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: .bold,
                            color: context.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go("/transactions"),
                          child: Text(
                            context.tr('see_all'),
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Recent Transaction List
                if (recent.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: EmptyView(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    sliver: SliverToBoxAdapter(
                      child: Container(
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
                          itemCount: recent.length,
                          itemBuilder: (context, index) {
                            final tx = recent[index];
                            return TransactionRow(
                              transaction: tx,
                              currencyFormat: currencyFormat,
                              showMonthAndDay: true,
                              onTap: () =>
                                  TransactionDetailSheet.show(context, tx),
                            );
                          },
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

class _HeroStatItem extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const _HeroStatItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const .all(7),
          decoration: BoxDecoration(color: iconBgColor, shape: .circle),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: .ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: .bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
