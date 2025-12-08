import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// หน้าตั้งค่า
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _notificationEnabled = StorageService.isNotificationEnabled();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ตั้งค่า'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Notifications section
          _buildSection(
            title: 'การแจ้งเตือน',
            children: [
              _SettingTile(
                icon: Icons.notifications_outlined,
                title: 'แจ้งเตือนช่วงยื่นภาษี',
                subtitle: 'รับการแจ้งเตือนเมื่อถึงช่วงยื่นภาษี (ม.ค.-มี.ค.)',
                trailing: Switch(
                  value: _notificationEnabled,
                  onChanged: _onNotificationToggle,
                  activeColor: AppColors.primary,
                ),
              ),
              if (_notificationEnabled)
                _SettingTile(
                  icon: Icons.calendar_today,
                  title: 'ทดสอบการแจ้งเตือน',
                  subtitle: 'ส่งการแจ้งเตือนทดสอบ',
                  onTap: _testNotification,
                ).animate().fadeIn(),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Data section
          _buildSection(
            title: 'ข้อมูล',
            children: [
              _SettingTile(
                icon: Icons.delete_outline,
                title: 'ลบข้อมูลทั้งหมด',
                subtitle: 'ลบประวัติการคำนวณและการตั้งค่าทั้งหมด',
                titleColor: AppColors.error,
                onTap: _showClearDataDialog,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // About section
          _buildSection(
            title: 'เกี่ยวกับ',
            children: [
              _SettingTile(
                icon: Icons.info_outline,
                title: 'เวอร์ชัน',
                subtitle: '1.0.0',
              ),
              _SettingTile(
                icon: Icons.article_outlined,
                title: 'เงื่อนไขการใช้งาน',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.privacy_tip_outlined,
                title: 'นโยบายความเป็นส่วนตัว',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.code,
                title: 'เครดิต',
                subtitle: 'พัฒนาโดย HowToTax Team',
                onTap: _showCreditsDialog,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // Tax info
          _buildTaxInfoCard(),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title,
            style: AppTypography.label.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildTaxInfoCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.info.withOpacity(0.1),
            AppColors.info.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.info.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.info),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'ข้อมูลภาษี ปี 2567',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '• ยื่นภาษี: 1 ม.ค. - 31 มี.ค. 2568\n'
            '• ยื่นออนไลน์: ขยายถึง 8 เม.ย. 2568\n'
            '• เว็บไซต์: rd.go.th\n'
            '• สายด่วน: 1161',
            style: AppTypography.bodyMedium.copyWith(
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onNotificationToggle(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (granted) {
        final nextYear = DateTime.now().month > 3
            ? DateTime.now().year + 1
            : DateTime.now().year;
        await NotificationService.scheduleTaxSeasonReminders(nextYear);
        setState(() => _notificationEnabled = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('เปิดการแจ้งเตือนแล้ว')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('กรุณาอนุญาตการแจ้งเตือนในการตั้งค่าระบบ'),
            ),
          );
        }
      }
    } else {
      await NotificationService.cancelAll();
      setState(() => _notificationEnabled = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ปิดการแจ้งเตือนแล้ว')),
        );
      }
    }
  }

  Future<void> _testNotification() async {
    await NotificationService.showTestNotification();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ส่งการแจ้งเตือนทดสอบแล้ว')),
      );
    }
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบข้อมูลทั้งหมด?'),
        content: const Text(
          'การกระทำนี้จะลบประวัติการคำนวณและการตั้งค่าทั้งหมด\n\nไม่สามารถเลิกทำได้',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              await StorageService.deleteAllIncomeData();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ลบข้อมูลทั้งหมดแล้ว')),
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

  void _showCreditsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('เครดิต'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HowToTax',
              style: AppTypography.heading3,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'แอปคำนวณภาษีเงินได้บุคคลธรรมดา\n\n'
              'พัฒนาต่อยอดจากโปรเจค "HOW TO TAX?" โดย Tae Prasongpongchai\n\n'
              'ออกแบบมาเพื่อให้ทุกคนสามารถเรียนรู้และคำนวณภาษีได้ง่ายๆ',
              style: AppTypography.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: (titleColor ?? AppColors.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                icon,
                color: titleColor ?? AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTypography.bodySmall,
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: AppColors.textHint,
              ),
          ],
        ),
      ),
    );
  }
}
