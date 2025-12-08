import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

/// Cover/Landing screen for the app
/// ออกแบบสวยงาม เหมือนเว็บเดิม
class CoverScreen extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback? onLearn;

  const CoverScreen({
    super.key,
    required this.onStart,
    this.onLearn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Logo circle with animation
                _buildLogo().animate().fadeIn(duration: 600.ms).scale(
                      begin: const Offset(0.8, 0.8),
                      curve: Curves.elasticOut,
                      duration: 800.ms,
                    ),

                const SizedBox(height: 40),

                // Subtitle
                Text(
                  'ภาษีคิดยังไง? คำนวณภาษียากจัง?',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

                const SizedBox(height: 12),

                Text(
                  'มาลองคิดภาษีแบบ "เห็นภาพ"\nผ่าน data visualization กัน!',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                const SizedBox(height: 48),

                // Start button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'เริ่มคำนวณภาษี',
                          style: AppTypography.button.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),

                const SizedBox(height: 16),

                // Learn button (optional)
                if (onLearn != null)
                  TextButton.icon(
                    onPressed: onLearn,
                    icon: const Icon(Icons.school_outlined),
                    label: const Text('เรียนรู้เรื่องภาษีก่อน'),
                  ).animate().fadeIn(delay: 600.ms),

                const Spacer(),

                // Features highlights
                _buildFeatures().animate().fadeIn(delay: 700.ms),

                const SizedBox(height: 24),

                // Credits
                Text(
                  'a data visualization experiment',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Original design by Tae Prasongpongchai',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 60,
            spreadRadius: 10,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'HOW',
            style: AppTypography.heading1.copyWith(
              fontSize: 38,
              height: 1.0,
              letterSpacing: 2,
            ),
          ),
          Text(
            'TO',
            style: AppTypography.heading1.copyWith(
              fontSize: 38,
              height: 1.0,
              letterSpacing: 2,
            ),
          ),
          Text(
            'TAX?',
            style: AppTypography.heading1.copyWith(
              fontSize: 46,
              height: 1.0,
              color: AppColors.tax,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _FeatureItem(
            icon: Icons.calculate_outlined,
            label: 'คำนวณง่าย',
          ),
          _FeatureItem(
            icon: Icons.bar_chart,
            label: 'เห็นภาพชัด',
          ),
          _FeatureItem(
            icon: Icons.save_outlined,
            label: 'บันทึกได้',
          ),
          _FeatureItem(
            icon: Icons.notifications_outlined,
            label: 'แจ้งเตือน',
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
