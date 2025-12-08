import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Colored pill/badge widget for highlighting terms
/// Replaces the React Pill component
class PillBadge extends StatelessWidget {
  final String text;
  final Color color;
  final bool bold;
  final double? fontSize;

  const PillBadge({
    super.key,
    required this.text,
    required this.color,
    this.bold = false,
    this.fontSize,
  });

  /// Factory constructors for common pill types
  factory PillBadge.income(String text, {bool bold = false}) {
    return PillBadge(text: text, color: AppColors.incomeText, bold: bold);
  }

  factory PillBadge.expense(String text, {bool bold = false}) {
    return PillBadge(text: text, color: AppColors.expenseText, bold: bold);
  }

  factory PillBadge.allowance(String text, {bool bold = false}) {
    return PillBadge(text: text, color: AppColors.allowanceText, bold: bold);
  }

  factory PillBadge.tax(String text, {bool bold = false}) {
    return PillBadge(text: text, color: AppColors.taxText, bold: bold);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          fontSize: fontSize ?? 14,
        ),
      ),
    );
  }
}

/// Inline text with colored background for highlighting within text
class InlineHighlight extends StatelessWidget {
  final String text;
  final Color color;
  final bool bold;

  const InlineHighlight({
    super.key,
    required this.text,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    );
  }
}
