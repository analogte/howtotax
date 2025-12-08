import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Net income equation display widget
/// Shows: รายได้ - ค่าใช้จ่าย - ค่าลดหย่อน = เงินได้สุทธิ
class NetIncomeEquation extends StatelessWidget {
  final double income;
  final double expense;
  final double allowance;
  final double netIncome;
  final bool showLabels;

  const NetIncomeEquation({
    super.key,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.netIncome,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          if (showLabels)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'สูตรคำนวณเงินได้สุทธิ',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _EquationItem(
                  label: 'รายได้',
                  value: income,
                  color: AppColors.incomeText,
                ),
                _OperatorText('−'),
                _EquationItem(
                  label: 'ค่าใช้จ่าย',
                  value: expense,
                  color: AppColors.expenseText,
                ),
                _OperatorText('−'),
                _EquationItem(
                  label: 'ลดหย่อน',
                  value: allowance,
                  color: AppColors.allowanceText,
                ),
                _OperatorText('='),
                _EquationItem(
                  label: 'เงินได้สุทธิ',
                  value: netIncome,
                  color: AppColors.incomeText,
                  isBold: true,
                  isHighlighted: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EquationItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isBold;
  final bool isHighlighted;

  const _EquationItem({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: isHighlighted
          ? BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            Formatters.currencyCompact(value),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 14 : 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _OperatorText extends StatelessWidget {
  final String operator;

  const _OperatorText(this.operator);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        operator,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 18,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}

/// Compact equation for inline display
class NetIncomeEquationCompact extends StatelessWidget {
  final double income;
  final double expense;
  final double allowance;
  final double netIncome;

  const NetIncomeEquationCompact({
    super.key,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.netIncome,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        _CompactItem(Formatters.currencyCompact(income), AppColors.incomeText),
        Text(' − ', style: TextStyle(color: AppColors.textMuted)),
        _CompactItem(Formatters.currencyCompact(expense), AppColors.expenseText),
        Text(' − ', style: TextStyle(color: AppColors.textMuted)),
        _CompactItem(Formatters.currencyCompact(allowance), AppColors.allowanceText),
        Text(' = ', style: TextStyle(color: AppColors.textMuted)),
        _CompactItem(Formatters.currencyCompact(netIncome), AppColors.incomeText, isBold: true),
      ],
    );
  }
}

class _CompactItem extends StatelessWidget {
  final String value;
  final Color color;
  final bool isBold;

  const _CompactItem(this.value, this.color, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: TextStyle(
        color: color,
        fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
        fontSize: isBold ? 16 : 14,
      ),
    );
  }
}
