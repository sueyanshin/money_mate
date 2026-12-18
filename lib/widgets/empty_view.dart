import 'package:flutter/material.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/theme/app_colors.dart';

class EmptyView extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final String? message;
  const new({super.key, this.icon, this.title, this.message});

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
              padding: const .all(4),
              decoration: BoxDecoration(
                color: context.incomeBg,
                borderRadius: .circular(50),
              ),
              child: Icon(
                icon ?? Icons.money_off_rounded,
                color: context.incomeAccent,
                size: 32,
              ),
            ),
            Text(
              title ?? "No transactions yet",
              style: theme.textTheme.titleLarge!.copyWith(
                fontSize: 14,
                fontWeight: .w600,
              ),
            ),
            Text(
              message ?? "You haven't recorded any expenses or income. \nClick + button to add your first record.",
              textAlign: .center,
              style: TextStyle(fontSize: 12, color: context.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
