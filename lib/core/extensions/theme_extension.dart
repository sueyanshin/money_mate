import 'package:flutter/material.dart';

extension AppThemeExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  bool get isDark => theme.brightness == Brightness.dark;

  Color get cardBg => theme.cardColor;
  Color get textPrimary => theme.colorScheme.onSurface;
  // Color get textSecondary => theme.colorScheme.onSurfaceVariant;
  Color get textSecondary =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get subtleSurface =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
  // Color get borderColor =>
  //     isDark ? const Color(0xFF273549) : Colors.grey.shade200;
  Color get borderColor =>
      isDark ? const Color(0xFF273549) : const Color(0xFFE2E8F0);

  // Semantic Income / Expense surfaces & accents
  Color get incomeBg => isDark
      ? const Color(0xFF064E3B).withValues(alpha: 0.45)
      : const Color(0xFFECFDF5);
  Color get incomeAccent =>
      isDark ? const Color(0xFF34D399) : const Color(0xFF059669);

  Color get expenseBg => isDark
      ? const Color(0xFF7F1D1D).withValues(alpha: 0.35)
      : const Color(0xFFFEF2F2);
  Color get expenseAccent =>
      isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
}
