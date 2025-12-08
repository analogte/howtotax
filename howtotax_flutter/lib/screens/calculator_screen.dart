import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tax_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tax_bracket_chart.dart';
import '../widgets/income_slider.dart';
import '../widgets/net_income_equation.dart';
import '../widgets/pill_badge.dart';

/// Main calculator screen with inputs and visualization
/// Replaces the main App.jsx from React
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<TaxState>(
          builder: (context, taxState, child) {
            return Column(
              children: [
                // Chart area
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: TaxBracketChart(
                      netIncome: taxState.netIncome,
                      income: taxState.totalIncome,
                      expense: taxState.expense,
                      allowance: taxState.allowance,
                      tax: taxState.tax,
                      showBrackets: true,
                    ),
                  ),
                ),
                // Controls area
                Expanded(
                  flex: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Tax result summary
                        _TaxResultCard(taxState: taxState),
                        const SizedBox(height: 16),
                        // Net income equation
                        NetIncomeEquation(
                          income: taxState.totalIncome,
                          expense: taxState.expense,
                          allowance: taxState.allowance,
                          netIncome: taxState.netIncome,
                          highlight: {
                            'income': true,
                            'expense': true,
                            'allowance': true,
                            'netIncome': true,
                          },
                        ),
                        const SizedBox(height: 20),
                        // Income sliders
                        Text(
                          'รายได้ของคุณ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        IncomeSlider(
                          label: 'เงินเดือน (ทั้งปี รวมโบนัส)',
                          sublabel: 'เงินได้ประเภทที่ 1',
                          value: taxState.salary,
                          min: 0,
                          max: 2000000,
                          color: AppColors.income,
                          onChanged: taxState.setSalary,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: CompactSlider(
                                label: 'ฟรีแลนซ์ / ปี',
                                value: taxState.freelance,
                                min: 0,
                                max: 1000000,
                                color: AppColors.income,
                                onChanged: taxState.setFreelance,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CompactSlider(
                                label: 'ขายของ / ปี',
                                value: taxState.merchant,
                                min: 0,
                                max: 1000000,
                                color: AppColors.income,
                                onChanged: taxState.setMerchant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Expense breakdown
                        _ExpenseBreakdownCard(taxState: taxState),
                        const SizedBox(height: 16),
                        // Allowance slider
                        Text(
                          'ค่าลดหย่อน',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        IncomeSlider(
                          label: 'ค่าลดหย่อนรวม',
                          sublabel: 'ขั้นต่ำ 60,000 (ส่วนตัว)',
                          value: taxState.allowance,
                          min: 60000,
                          max: (taxState.totalIncome - taxState.expense).clamp(60000, 2000000),
                          color: AppColors.allowance,
                          onChanged: taxState.setAllowance,
                        ),
                        const SizedBox(height: 24),
                        // Reset button
                        OutlinedButton.icon(
                          onPressed: taxState.reset,
                          icon: const Icon(Icons.refresh),
                          label: const Text('เริ่มใหม่'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Tax result summary card
class _TaxResultCard extends StatelessWidget {
  final TaxState taxState;

  const _TaxResultCard({required this.taxState});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.taxSurface,
            AppColors.tax.withValues(alpha: 0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.tax.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'ภาษีที่ต้องจ่าย',
            style: TextStyle(
              color: AppColors.taxText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                taxState.formatNumber(taxState.tax),
                style: TextStyle(
                  color: AppColors.taxText,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'บาท',
                style: TextStyle(
                  color: AppColors.taxText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          PillBadge.tax(
            'คิดเป็น ${taxState.effectiveRate.toStringAsFixed(1)}% ของรายได้',
          ),
        ],
      ),
    );
  }
}

/// Expense breakdown explanation card
class _ExpenseBreakdownCard extends StatelessWidget {
  final TaxState taxState;

  const _ExpenseBreakdownCard({required this.taxState});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.expenseSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.expense.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge.expense('ค่าใช้จ่าย', bold: true),
              const Spacer(),
              Text(
                taxState.formatNumber(taxState.expense),
                style: TextStyle(
                  color: AppColors.expenseText,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                ' บาท',
                style: TextStyle(
                  color: AppColors.expenseText,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ExpenseRow(
            label: 'เงินเดือน + ฟรีแลนซ์',
            description: '50% (สูงสุด 100,000)',
            value: taxState.expense40_1_2,
          ),
          const SizedBox(height: 8),
          _ExpenseRow(
            label: 'ขายของ',
            description: '60%',
            value: taxState.expense40_8,
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  final String label;
  final String description;
  final double value;

  const _ExpenseRow({
    required this.label,
    required this.description,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${_formatNumber(value.round())} บาท',
          style: TextStyle(
            color: AppColors.expenseText,
            fontWeight: FontWeight.w600,
            fontSize: 13,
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
