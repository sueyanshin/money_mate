import 'package:flutter/material.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.errorMessage, this.onRetry});
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 32),
            child: Column(
              mainAxisSize: .min,
              mainAxisAlignment: .center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: context.expenseAccent,
                  size: 56,
                ),
                const SizedBox(height: 12),
                Text(
                  errorMessage ?? context.tr('something_went_wrong'),
                  textAlign: .center,
                  style: theme.textTheme.titleLarge!.copyWith(
                    fontSize: 18,
                    height: 1.35,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onRetry,
                    child: Text(context.tr('try_again')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
