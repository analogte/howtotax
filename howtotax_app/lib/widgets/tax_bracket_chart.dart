import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/tax_bracket.dart';
import '../utils/formatters.dart';

/// กราฟแสดงขั้นบันไดภาษี
/// แสดงให้เห็นว่าเงินได้ตกอยู่ในขั้นไหน
class TaxBracketChart extends StatelessWidget {
  final double netIncome;
  final List<BracketDetail> breakdown;
  final double totalTax;

  const TaxBracketChart({
    super.key,
    required this.netIncome,
    required this.breakdown,
    required this.totalTax,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ขั้นบันไดภาษี',
            style: AppTypography.heading3,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'ดูว่าเงินได้สุทธิของคุณเสียภาษีในแต่ละขั้นเท่าไหร่',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Bar chart
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxY(),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    tooltipPadding: const EdgeInsets.all(AppSpacing.sm),
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final bracket = ThaiTaxBrackets.brackets[group.x.toInt()];
                      return BarTooltipItem(
                        '${bracket.rate.toInt()}%\n${Formatters.currency(rod.toY)} บาท',
                        AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < ThaiTaxBrackets.brackets.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${ThaiTaxBrackets.brackets[idx].rate.toInt()}%',
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          Formatters.currencyCompact(value),
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getMaxY() / 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.textHint.withOpacity(0.2),
                    strokeWidth: 1,
                  ),
                ),
                barGroups: _buildBarGroups(),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Legend
          _buildLegend(),
        ],
      ),
    );
  }

  double _getMaxY() {
    double max = 0;
    for (final detail in breakdown) {
      if (detail.taxableAmount > max) {
        max = detail.taxableAmount;
      }
    }
    return max > 0 ? max * 1.2 : 500000;
  }

  List<BarChartGroupData> _buildBarGroups() {
    return List.generate(ThaiTaxBrackets.brackets.length, (index) {
      final bracket = ThaiTaxBrackets.brackets[index];
      final detail = breakdown.where((d) => d.bracket.rate == bracket.rate).firstOrNull;
      final taxableAmount = detail?.taxableAmount ?? 0;
      final isActive = taxableAmount > 0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: isActive ? taxableAmount : 0,
            color: isActive ? _getBarColor(bracket.rate) : AppColors.textHint.withOpacity(0.2),
            width: 28,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    });
  }

  Color _getBarColor(double rate) {
    if (rate == 0) return AppColors.success;
    if (rate <= 10) return AppColors.allowance;
    if (rate <= 20) return AppColors.warning;
    return AppColors.tax;
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        _LegendItem(color: AppColors.success, label: 'ยกเว้น (0%)'),
        _LegendItem(color: AppColors.allowance, label: 'ต่ำ (5-10%)'),
        _LegendItem(color: AppColors.warning, label: 'กลาง (15-20%)'),
        _LegendItem(color: AppColors.tax, label: 'สูง (25-35%)'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.bodySmall,
        ),
      ],
    );
  }
}

/// Staircase visualization (เหมือนเว็บเดิม)
class TaxStaircaseChart extends StatelessWidget {
  final double netIncome;
  final double totalTax;

  const TaxStaircaseChart({
    super.key,
    required this.netIncome,
    required this.totalTax,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ภาษีแบบขั้นบันได',
            style: AppTypography.heading3,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Staircase visualization
          SizedBox(
            height: 200,
            child: CustomPaint(
              size: const Size(double.infinity, 200),
              painter: _StaircasePainter(
                netIncome: netIncome,
                brackets: ThaiTaxBrackets.brackets,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Income marker
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.income.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: AppColors.income,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_upward,
                      color: AppColors.income,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'เงินได้สุทธิ: ${Formatters.currency(netIncome)} บาท',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.income,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StaircasePainter extends CustomPainter {
  final double netIncome;
  final List<TaxBracket> brackets;

  _StaircasePainter({
    required this.netIncome,
    required this.brackets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final maxIncome = 5000000.0; // 5M
    final scaleX = size.width / maxIncome;
    final scaleY = size.height / 35; // max 35%

    // Draw brackets
    for (int i = 0; i < brackets.length && brackets[i].maxIncome <= maxIncome; i++) {
      final bracket = brackets[i];
      final x1 = bracket.minIncome * scaleX;
      final x2 = (bracket.maxIncome == double.infinity ? maxIncome : bracket.maxIncome) * scaleX;
      final y = size.height - (bracket.rate * scaleY);

      final isActive = netIncome > bracket.minIncome;

      paint.color = isActive
          ? AppColors.tax.withOpacity(0.3)
          : AppColors.textHint.withOpacity(0.1);

      strokePaint.color = isActive
          ? AppColors.tax
          : AppColors.textHint.withOpacity(0.3);

      // Draw filled rectangle
      canvas.drawRect(
        Rect.fromLTRB(x1, y, x2, size.height),
        paint,
      );

      // Draw border
      canvas.drawRect(
        Rect.fromLTRB(x1, y, x2, size.height),
        strokePaint,
      );
    }

    // Draw income line
    if (netIncome > 0) {
      final incomeX = (netIncome.clamp(0, maxIncome)) * scaleX;
      final incomePaint = Paint()
        ..color = AppColors.income
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(incomeX, 0),
        Offset(incomeX, size.height),
        incomePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
