import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/tax_provider.dart';
import '../widgets/tax_summary_card.dart';
import '../utils/formatters.dart';
import 'calculator_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// หน้าหลัก - ออกแบบให้ใช้งานง่าย สวยงาม
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
              const SizedBox(height: AppSpacing.xl),

              // Quick action buttons
              _buildQuickActions(context),
              const SizedBox(height: AppSpacing.xl),

              // Last calculation summary
              _buildLastCalculation(context),
              const SizedBox(height: AppSpacing.xl),

              // Tax info cards
              _buildInfoCards(context),
              const SizedBox(height: AppSpacing.xl),

              // Tips section
              _buildTipsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'สวัสดี! 👋',
              style: AppTypography.heading2,
            ).animate().fadeIn().slideX(begin: -0.2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'มาคำนวณภาษีกันเถอะ',
              style: AppTypography.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2),
          ],
        ),
        Row(
          children: [
            // History button
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              },
              icon: const Icon(Icons.history),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Settings button
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              icon: const Icon(Icons.settings_outlined),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'เริ่มต้นใช้งาน',
          style: AppTypography.heading3,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.calculate,
                title: 'คำนวณภาษี',
                subtitle: 'เริ่มคำนวณใหม่',
                color: AppColors.primary,
                onTap: () {
                  context.read<TaxProvider>().newCalculation();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalculatorScreen(),
                    ),
                  );
                },
              ).animate().fadeIn().scale(
                    begin: const Offset(0.9, 0.9),
                    delay: 200.ms,
                  ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _ActionCard(
                icon: Icons.school,
                title: 'เรียนรู้',
                subtitle: 'ทำความเข้าใจภาษี',
                color: AppColors.info,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalculatorScreen(startWithTutorial: true),
                    ),
                  );
                },
              ).animate().fadeIn().scale(
                    begin: const Offset(0.9, 0.9),
                    delay: 300.ms,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLastCalculation(BuildContext context) {
    return Consumer<TaxProvider>(
      builder: (context, provider, _) {
        if (provider.totalIncome == 0) {
          return _EmptyCalculationCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalculatorScreen()),
              );
            },
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'การคำนวณล่าสุด',
                  style: AppTypography.heading3,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CalculatorScreen()),
                    );
                  },
                  child: const Text('แก้ไข'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TaxSummaryCard(
              totalIncome: provider.totalIncome,
              totalExpense: provider.totalExpense,
              totalAllowance: provider.totalAllowance,
              netIncome: provider.netIncome,
              totalTax: provider.totalTax,
              effectiveRate: provider.effectiveRate,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CalculatorScreen()),
                );
              },
            ).animate().fadeIn().slideY(begin: 0.1),
          ],
        );
      },
    );
  }

  Widget _buildInfoCards(BuildContext context) {
    final now = DateTime.now();
    final isTaxSeason = now.month >= 1 && now.month <= 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ข้อมูลสำคัญ',
          style: AppTypography.heading3,
        ),
        const SizedBox(height: AppSpacing.md),

        if (isTaxSeason)
          _InfoCard(
            icon: Icons.warning_amber_rounded,
            title: 'ช่วงยื่นภาษี!',
            description: 'ยื่นภาษีได้ถึง 31 มี.ค. ${now.year + 543}',
            color: AppColors.warning,
          ).animate().fadeIn().shake(delay: 500.ms),

        const SizedBox(height: AppSpacing.md),

        _InfoCard(
          icon: Icons.info_outline,
          title: 'ปีภาษี ${now.year + 542}',
          description: 'ยื่นภาษีปี ${now.year + 542} ภายใน ม.ค.-มี.ค. ${now.year + 543}',
          color: AppColors.info,
        ),
      ],
    );
  }

  Widget _buildTipsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'เคล็ดลับประหยัดภาษี',
          style: AppTypography.heading3,
        ),
        const SizedBox(height: AppSpacing.md),
        _TipCard(
          icon: Icons.savings,
          title: 'ค่าลดหย่อนส่วนตัว',
          description: 'ทุกคนได้ 60,000 บาท โดยอัตโนมัติ',
        ),
        const SizedBox(height: AppSpacing.sm),
        _TipCard(
          icon: Icons.family_restroom,
          title: 'ค่าลดหย่อนครอบครัว',
          description: 'คู่สมรส 60,000 | บุตร 30,000/คน | พ่อแม่ 30,000/คน',
        ),
        const SizedBox(height: AppSpacing.sm),
        _TipCard(
          icon: Icons.shield,
          title: 'ประกันและกองทุน',
          description: 'ประกันชีวิต/สุขภาพ, SSF, RMF ช่วยลดภาษีได้',
        ),
      ],
    );
  }
}

/// Card สำหรับ Quick Action
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: AppTypography.heading3.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card เมื่อยังไม่มีการคำนวณ
class _EmptyCalculationCard extends StatelessWidget {
  final VoidCallback onTap;

  const _EmptyCalculationCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 64,
              color: AppColors.primary.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'เริ่มคำนวณภาษีของคุณ',
              style: AppTypography.heading3.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'กดเพื่อเริ่มต้น',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Info card
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  description,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tip card
class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _TipCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.allowance, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
