import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';

class AmountTextFieldCard extends StatelessWidget {
  const AmountTextFieldCard({
    super.key,
    required this.isExpense,
    required TextEditingController amountController,
  }) : _amountController = amountController;

  final bool isExpense;
  final TextEditingController _amountController;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  context.tr('amount'),
                  style: const TextStyle(fontSize: 12, fontWeight: .bold),
                ),
                Container(
                  padding: .symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isExpense ? context.expenseBg : context.incomeBg,
                    borderRadius: .circular(20),
                  ),
                  child: Text(
                    isExpense
                        ? context.tr('cash_outflow')
                        : context.tr('cash_inflow'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: .bold,
                      color: isExpense
                          ? context.expenseAccent
                          : context.incomeAccent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              autofocus: true,
              textAlign: .center,
              maxLength: 13,
              maxLines: 1,
              keyboardType: .numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              textInputAction: .done,
              style: const TextStyle(fontSize: 30, fontWeight: .bold),
              decoration: InputDecoration(
                counterText: '',
                fillColor: context.cardBg,
                floatingLabelBehavior: .always,
                prefixText: 'MMK ',
                prefixStyle: TextStyle(
                  color: context.textSecondary,
                  fontSize: 20,
                ),
                hintText: "10000",
                hintStyle: TextStyle(
                  fontSize: 30,
                  color: context.textSecondary.withValues(alpha: 0.3),
                ),
                border: OutlineInputBorder(
                  borderSide: .none,
                  borderRadius: .circular(18),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: .none,
                  borderRadius: .circular(18),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: .none,
                  borderRadius: .circular(18),
                ),
                errorBorder: const OutlineInputBorder(borderSide: .none),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.tr('amount_required');
                }
                final parsed = double.tryParse(
                  value.replaceAll(',', '').trim(),
                );
                if (parsed == null || parsed <= 0) {
                  return context.tr('amount_invalid');
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
