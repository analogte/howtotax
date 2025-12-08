import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/tax_provider.dart';
import '../widgets/tax_summary_card.dart';
import '../utils/formatters.dart';
import '../services/tax_calculation_service.dart';
import 'calculator_screen.dart';

/// หน้าประวัติการคำนวณ
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ประวัติการคำนวณ'),
        actions: [
          Consumer<TaxProvider>(
            builder: (context, provider, _) {
              if (provider.savedRecords.isEmpty) return const SizedBox();
              return IconButton(
                onPressed: () => _showClearDialog(context, provider),
                icon: const Icon(Icons.delete_outline),
              );
            },
          ),
        ],
      ),
      body: Consumer<TaxProvider>(
        builder: (context, provider, _) {
          if (provider.savedRecords.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: provider.savedRecords.length,
            itemBuilder: (context, index) {
              final record = provider.savedRecords[index];
              final result = TaxCalculationService.calculate(record);

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: TaxSummaryMiniCard(
                  title: record.name,
                  totalTax: result.totalTax,
                  effectiveRate: result.effectiveRate,
                  date: record.updatedAt,
                  onTap: () {
                    provider.loadRecord(record.id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CalculatorScreen(),
                      ),
                    );
                  },
                  onDelete: () {
                    provider.deleteRecord(record.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('ลบแล้ว'),
                        action: SnackBarAction(
                          label: 'เลิกทำ',
                          onPressed: () {
                            // TODO: Implement undo
                          },
                        ),
                      ),
                    );
                  },
                ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<TaxProvider>().newCalculation();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CalculatorScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('คำนวณใหม่'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: AppColors.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'ยังไม่มีประวัติ',
            style: AppTypography.heading3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'บันทึกการคำนวณภาษีของคุณเพื่อดูภายหลัง',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textHint,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () {
              context.read<TaxProvider>().newCalculation();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalculatorScreen()),
              );
            },
            icon: const Icon(Icons.calculate),
            label: const Text('เริ่มคำนวณภาษี'),
          ),
        ],
      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
    );
  }

  void _showClearDialog(BuildContext context, TaxProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบประวัติทั้งหมด?'),
        content: const Text('การกระทำนี้ไม่สามารถเลิกทำได้'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.deleteRecord(''); // Clear all
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ลบประวัติทั้งหมดแล้ว')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('ลบทั้งหมด'),
          ),
        ],
      ),
    );
  }
}
