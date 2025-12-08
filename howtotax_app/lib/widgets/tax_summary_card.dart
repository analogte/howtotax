import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Card แสดงสรุปผลภาษี
/// ออกแบบให้อ่านง่าย เห็นชัด
class TaxSummaryCard extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final double totalAllowance;
  final double netIncome;
  final double totalTax;
  final double effectiveRate;
  final bool showDetails;
  final VoidCallback? onTap;

  const TaxSummaryCard({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalAllowance,
    required this.netIncome,
    required this.totalTax,
    required this.effectiveRate,
    this.showDetails = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary,
              AppColors.primaryLight,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.strong,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ภาษีที่ต้องจ่าย',
                  style: AppTypography.bodyLarge.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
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
                    'อัตราแท้จริง ${effectiveRate.toStringAsFixed(1)}%',
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Main tax amount
            Text(
              '${Formatters.currency(totalTax)} บาท',
              style: AppTypography.numberLarge.copyWith(
                color: Colors.white,
                fontSize: 42,
              ),
            ).animate().fadeIn().scale(
                  begin: const Offset(0.8, 0.8),
                  duration: 400.ms,
                  curve: Curves.easeOut,
                ),

            // Monthly
            Text(
              'หรือประมาณ ${Formatters.currency(totalTax / 12)} บาท/เดือน',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),

            if (showDetails) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(color: Colors.white24),
              const SizedBox(height: AppSpacing.md),

              // Details
              _DetailRow(
                label: 'รายได้รวม',
                value: totalIncome,
                color: AppColors.income,
              ),
              const SizedBox(height: AppSpacing.sm),
              _DetailRow(
                label: 'หักค่าใช้จ่าย',
                value: -totalExpense,
                color: AppColors.expense,
              ),
              const SizedBox(height: AppSpacing.sm),
              _DetailRow(
                label: 'หักค่าลดหย่อน',
                value: -totalAllowance,
                color: AppColors.allowance,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(color: Colors.white24),
              const SizedBox(height: AppSpacing.sm),
              _DetailRow(
                label: 'เงินได้สุทธิ',
                value: netIncome,
                color: Colors.white,
                isBold: true,
              ),
            ],

            if (onTap != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ดูรายละเอียด',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isBold;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        Text(
          '${value >= 0 ? '' : '-'}${Formatters.currency(value.abs())}',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Card แบบย่อ สำหรับแสดงในหน้า list
class TaxSummaryMiniCard extends StatelessWidget {
  final String title;
  final double totalTax;
  final double effectiveRate;
  final DateTime date;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TaxSummaryMiniCard({
    super.key,
    required this.title,
    required this.totalTax,
    required this.effectiveRate,
    required this.date,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(title + date.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.soft,
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        Formatters.relativeTime(date),
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),

                // Tax amount
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${Formatters.currency(totalTax)} บาท',
                      style: AppTypography.numberMedium.copyWith(
                        color: AppColors.tax,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '${effectiveRate.toStringAsFixed(1)}%',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textHint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
