import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/tax_provider.dart';
import '../widgets/tax_summary_card.dart';
import '../widgets/tax_bracket_chart.dart';
import '../widgets/tax_visualization_chart.dart';
import '../widgets/net_income_equation.dart';
import '../utils/formatters.dart';

/// หน้าแสดงผลลัพธ์การคำนวณภาษี
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TaxProvider>(
        builder: (context, provider, _) {
          return CustomScrollView(
            slivers: [
              // App bar with result
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.primary,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                actions: [
                  IconButton(
                    onPressed: () => _shareResult(context, provider),
                    icon: const Icon(Icons.share, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () => _saveResult(context, provider),
                    icon: const Icon(Icons.bookmark_border, color: Colors.white),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildHeader(context, provider),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Tax breakdown
                    _buildTaxBreakdown(provider),
                    const SizedBox(height: AppSpacing.lg),

                    // Net income equation
                    NetIncomeEquation(
                      income: provider.totalIncome,
                      expense: provider.totalExpense,
                      allowance: provider.totalAllowance,
                      netIncome: provider.netIncome,
                    ).animate().fadeIn(delay: 150.ms),
                    const SizedBox(height: AppSpacing.lg),

                    // D3-like visualization chart
                    SizedBox(
                      height: 280,
                      child: TaxVisualizationChart(
                        netIncome: provider.netIncome,
                        income: provider.totalIncome,
                        expense: provider.totalExpense,
                        allowance: provider.totalAllowance,
                        tax: provider.totalTax,
                        showBrackets: true,
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: AppSpacing.lg),

                    // Tax bracket chart (bar chart)
                    TaxBracketChart(
                      netIncome: provider.netIncome,
                      breakdown: provider.breakdown,
                      totalTax: provider.totalTax,
                    ).animate().fadeIn(delay: 250.ms),
                    const SizedBox(height: AppSpacing.lg),

                    // Suggestions
                    if (provider.totalTax > 0) ...[
                      _buildSuggestions(provider),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Action buttons
                    _buildActionButtons(context, provider),
                    const SizedBox(height: AppSpacing.xl),

                    // Government link
                    _buildGovernmentLink(),
                    const SizedBox(height: AppSpacing.xxl),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TaxProvider provider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'ภาษีที่ต้องจ่าย',
                style: AppTypography.bodyLarge.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${Formatters.currency(provider.totalTax)} บาท',
                style: AppTypography.numberLarge.copyWith(
                  color: Colors.white,
                  fontSize: 48,
                ),
              ).animate().fadeIn().scale(
                    begin: const Offset(0.5, 0.5),
                    duration: 500.ms,
                    curve: Curves.elasticOut,
                  ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'อัตราภาษีแท้จริง ${provider.effectiveRate.toStringAsFixed(2)}%',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'หรือประมาณ ${Formatters.currency(provider.totalTax / 12)} บาท/เดือน',
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaxBreakdown(TaxProvider provider) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'สรุปการคำนวณ',
            style: AppTypography.heading3,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Income
          _BreakdownRow(
            icon: Icons.account_balance_wallet,
            label: 'รายได้รวม',
            value: provider.totalIncome,
            color: AppColors.income,
          ),

          // Minus expense
          _BreakdownRow(
            icon: Icons.remove_circle_outline,
            label: 'หักค่าใช้จ่าย',
            value: provider.totalExpense,
            color: AppColors.expense,
            isNegative: true,
          ),

          // Minus allowance
          _BreakdownRow(
            icon: Icons.remove_circle_outline,
            label: 'หักค่าลดหย่อน',
            value: provider.totalAllowance,
            color: AppColors.allowance,
            isNegative: true,
          ),

          const Divider(height: AppSpacing.lg),

          // Net income
          _BreakdownRow(
            icon: Icons.functions,
            label: 'เงินได้สุทธิ',
            value: provider.netIncome,
            color: AppColors.textPrimary,
            isBold: true,
          ),

          const Divider(height: AppSpacing.lg),

          // Tax details by bracket
          Text(
            'ภาษีแต่ละขั้น',
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          ...provider.breakdown.map((detail) {
            return _BracketRow(
              rate: '${detail.bracket.rate.toInt()}%',
              income: detail.taxableAmount,
              tax: detail.taxAmount,
            );
          }),

          const Divider(height: AppSpacing.lg),

          // Total tax
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ภาษีที่ต้องจ่าย',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.tax,
                ),
              ),
              Text(
                '${Formatters.currency(provider.totalTax)} บาท',
                style: AppTypography.numberMedium.copyWith(
                  color: AppColors.tax,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }

  Widget _buildSuggestions(TaxProvider provider) {
    final suggestions = provider.getSuggestions();
    if (suggestions.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.success.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: AppColors.success),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'วิธีประหยัดภาษี',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...suggestions.map((suggestion) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: AppColors.success,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestion.title,
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          suggestion.description,
                          style: AppTypography.bodySmall,
                        ),
                        if (suggestion.potentialSaving > 0)
                          Text(
                            'ประหยัดได้ถึง ${Formatters.currency(suggestion.potentialSaving)} บาท',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildActionButtons(BuildContext context, TaxProvider provider) {
    return Column(
      children: [
        // Save button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _saveResult(context, provider),
            icon: const Icon(Icons.bookmark),
            label: const Text('บันทึกการคำนวณ'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // New calculation button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              provider.newCalculation();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('คำนวณใหม่'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 56),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGovernmentLink() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.language, color: AppColors.info),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ยื่นภาษีออนไลน์',
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'เว็บไซต์กรมสรรพากร',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.open_in_new, color: AppColors.info),
        ],
      ),
    );
  }

  void _shareResult(BuildContext context, TaxProvider provider) {
    final text = '''
ผลคำนวณภาษีจาก HowToTax

รายได้รวม: ${Formatters.currency(provider.totalIncome)} บาท
ค่าใช้จ่าย: ${Formatters.currency(provider.totalExpense)} บาท
ค่าลดหย่อน: ${Formatters.currency(provider.totalAllowance)} บาท
เงินได้สุทธิ: ${Formatters.currency(provider.netIncome)} บาท

ภาษีที่ต้องจ่าย: ${Formatters.currency(provider.totalTax)} บาท
อัตราภาษีแท้จริง: ${provider.effectiveRate.toStringAsFixed(2)}%
''';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('คัดลอกข้อมูลแล้ว'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveResult(BuildContext context, TaxProvider provider) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _SaveDialog(),
    );

    if (name != null && context.mounted) {
      await provider.saveRecord(name: name);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('บันทึกแล้ว!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _BreakdownRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;
  final Color color;
  final bool isNegative;
  final bool isBold;

  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isNegative = false,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '${isNegative ? '-' : ''}${Formatters.currency(value)} บาท',
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _BracketRow extends StatelessWidget {
  final String rate;
  final double income;
  final double tax;

  const _BracketRow({
    required this.rate,
    required this.income,
    required this.tax,
  });

  @override
  Widget build(BuildContext context) {
    if (income <= 0) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.tax.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              rate,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.tax,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              '${Formatters.currency(income)} บาท',
              style: AppTypography.bodySmall,
            ),
          ),
          Text(
            '= ${Formatters.currency(tax)} บาท',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.tax,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveDialog extends StatefulWidget {
  @override
  State<_SaveDialog> createState() => _SaveDialogState();
}

class _SaveDialogState extends State<_SaveDialog> {
  final _controller = TextEditingController(
    text: 'การคำนวณ ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year + 543}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('บันทึกการคำนวณ'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'ชื่อ',
          hintText: 'ตั้งชื่อการคำนวณนี้',
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('บันทึก'),
        ),
      ],
    );
  }
}
