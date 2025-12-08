import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Net income equation display widget
/// Shows: รายได้ - ค่าใช้จ่าย - ค่าลดหย่อน = เงินได้สุทธิ
class NetIncomeEquation extends StatelessWidget {
  final double income;
  final double expense;
  final double allowance;
  final double netIncome;
  final Map<String, bool> highlight;

  const NetIncomeEquation({
    super.key,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.netIncome,
    this.highlight = const {},
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _EquationItem(
            label: 'รายได้',
            value: income,
            color: AppColors.incomeText,
            isHighlighted: highlight['income'] ?? false,
          ),
          _OperatorText('−'),
          _EquationItem(
            label: 'ค่าใช้จ่าย',
            value: expense,
            color: AppColors.expenseText,
            isHighlighted: highlight['expense'] ?? false,
          ),
          _OperatorText('−'),
          _EquationItem(
            label: 'ลดหย่อน',
            value: allowance,
            color: AppColors.allowanceText,
            isHighlighted: highlight['allowance'] ?? false,
          ),
          _OperatorText('='),
          _EquationItem(
            label: 'เงินได้สุทธิ',
            value: netIncome,
            color: AppColors.incomeText,
            isHighlighted: highlight['netIncome'] ?? false,
            isBold: true,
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
  final bool isHighlighted;
  final bool isBold;

  const _EquationItem({
    required this.label,
    required this.value,
    required this.color,
    this.isHighlighted = false,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isHighlighted ? color : AppColors.textMuted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _formatNumber(value.round()),
          style: TextStyle(
            color: isHighlighted ? AppColors.text : AppColors.textMuted,
            fontWeight: isHighlighted || isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

class _OperatorText extends StatelessWidget {
  final String operator;

  const _OperatorText(this.operator);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        operator,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 16,
        ),
      ),
    );
  }
}
