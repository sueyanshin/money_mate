import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';

class TransactionDetailSheet extends StatelessWidget {
  final TransactionModel transaction;
  const new({super.key, required this.transaction});

  static Future<void> show(BuildContext context, TransactionModel transaction) {
    final transactionCubit = context.read<TransactionsCubit>();

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: transactionCubit,
        child: TransactionDetailSheet(transaction: transaction),
      ),
    );
  }

  Future<void> _onDelete(BuildContext context) async {
    final confirmed = await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete Transaction'),
        content: Text(
          'Are you sure you want to delete this transaction? This cannot be undone.',
        ),

        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            style: TextButton.styleFrom(foregroundColor: context.textSecondary),
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () => dialogContext.pop(true),
            style: TextButton.styleFrom(
              backgroundColor: context.expenseBg,
              foregroundColor: context.expenseAccent,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<TransactionsCubit>().deleteTransaction(transaction.id);
      if (context.mounted) {
        context.pop();
        context.showSnackBar('Transaction deleted');
      }
    }
  }

  void _onEdit(BuildContext context) {
    Navigator.of(context).pop();
    context.push("/add-transaction", extra: transaction);
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == TransactionType.expense;
    final badgeColor = Color(transaction.categoryColorValue);
    final amountColor = isExpense
        ? context.expenseAccent
        : context.incomeAccent;

    final formattedAmount = NumberFormat('#,##0.##').format(transaction.amount);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          mainAxisSize: .min,
          children: [
            // Drag Handle
            Container(
              width: 40,
              height: 4,
              margin: const .only(bottom: 20),
              decoration: BoxDecoration(
                color: context.textSecondary.withValues(alpha: 0.3),
                borderRadius: .circular(10),
              ),
            ),

            // category  icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.15),
                shape: .circle,
              ),
              child: Icon(
                IconData(
                  // ignore: non_const_argument_for_const_parameter
                  transaction.categoryIconCode,
                  fontFamily: 'MaterialIcons',
                ),
                color: badgeColor,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              transaction.title,
              textAlign: .center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: .bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),

            // Type
            Container(
              padding: .symmetric(horizontal: 10, vertical: 4),

              decoration: BoxDecoration(
                color: isExpense ? context.expenseBg : context.incomeBg,
                borderRadius: .circular(20),
              ),
              child: Text(
                isExpense ? "Expense" : "Income",

                style: TextStyle(
                  fontSize: 12,
                  fontWeight: .bold,
                  color: amountColor,
                ),
              ),
            ),

            const SizedBox(height: 16),
            // Amount
            Text(
              '${isExpense ? '-' : '+'} $formattedAmount ks',
              style: TextStyle(
                fontSize: 28,
                fontWeight: .bold,
                color: amountColor,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Detials Row
            _DetailRow(
              icon: Icons.category_outlined,
              label: 'Category',
              value: transaction.categoryName,
            ),
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Date & Time',
              value: DateFormat('MMM d, yyyy • h:mm a')
                  .format(transaction.dateTime),
            ),
            if (transaction.note != null && transaction.note!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _DetailRow(
                icon: Icons.note_outlined,
                label: "Note",
                value: transaction.note!,
              ),
            ],

            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _onDelete(context),
                    icon: Icon(Icons.delete_outline, size: 20),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.expenseAccent,
                      backgroundColor: context.expenseBg,
                      side: BorderSide(
                        color: context.expenseAccent.withValues(alpha: 0.3),
                      ),
                      padding: .symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _onEdit(context),
                    icon: Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.onPrimary,
                      backgroundColor: AppColors.primary,
                      padding: .symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const new({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .start,
      children: [
        Icon(icon, size: 18, color: context.textSecondary),
        const SizedBox(width: 10),

        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: context.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: .right,
            style: TextStyle(
              fontSize: 14,
              fontWeight: .w600,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
