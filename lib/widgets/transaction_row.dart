import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';

class TransactionRow extends StatelessWidget {
  final TransactionModel transaction;
  final NumberFormat currencyFormat;
  final VoidCallback onTap;
  final bool showMonthAndDay;

  const TransactionRow({
    super.key,
    required this.transaction,
    required this.currencyFormat,
    required this.onTap,
    this.showMonthAndDay = false,
  });

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == TransactionType.expense;
    final badgeColor = Color(transaction.categoryColorValue);
    final localizedCategory = context.trCategory(
      transaction.categoryId,
      transaction.categoryName,
    );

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

            // Title & Category Chip + Note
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
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      // Soft Tinted Category Chip
                      Flexible(
                        flex: 0,
                        child: Container(
                          padding: .symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.14),
                            borderRadius: .circular(6),
                          ),
                          child: Text(
                            localizedCategory,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.25,
                              fontWeight: .w600,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ),
                      if (transaction.note != null &&
                          transaction.note!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            transaction.note!,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textSecondary,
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

            // Right-aligned Amount & Time
            Column(
              crossAxisAlignment: .end,
              children: [
                Text(
                  "${isExpense ? '-' : '+'} ${currencyFormat.format(transaction.amount)} ks",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: .bold,
                    color: isExpense
                        ? context.expenseAccent
                        : context.incomeAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  showMonthAndDay
                      ? DateFormat("MMM d").format(transaction.dateTime)
                      : DateFormat('h:mm a').format(transaction.dateTime),
                  style: TextStyle(fontSize: 11, color: context.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
