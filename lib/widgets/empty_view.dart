import 'package:flutter/material.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';

class EmptyView extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final String? message;
  const EmptyView({super.key, this.icon, this.title, this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 32),
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          spacing: 8,
          children: [
            Container(
              padding: const .all(12),
              decoration: BoxDecoration(
                color: context.incomeBg,
                shape: .circle,
              ),
              child: Icon(
                icon ?? Icons.money_off_rounded,
                color: context.incomeAccent,
                size: 32,
              ),
            ),
            Text(
              title ?? context.tr('empty_transactions_title'),
              textAlign: .center,
              style: theme.textTheme.titleLarge!.copyWith(
                fontSize: 14,
                height: 1.35,
                fontWeight: .w600,
              ),
            ),
            Text(
              message ?? context.tr('empty_transactions_sub'),
              textAlign: .center,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: context.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
