import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/tax_provider.dart';
import '../widgets/money_input_field.dart';
import '../widgets/tax_summary_card.dart';
import '../widgets/tax_bracket_chart.dart';
import '../widgets/tax_visualization_chart.dart';
import '../widgets/net_income_equation.dart';
import '../utils/formatters.dart';
import 'result_screen.dart';

/// หน้าคำนวณภาษี - แบบ Step by Step
/// ออกแบบให้ใช้งานง่าย เหมาะกับทุกวัย
class CalculatorScreen extends StatefulWidget {
  final bool startWithTutorial;

  const CalculatorScreen({
    super.key,
    this.startWithTutorial = false,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  final int _totalPages = 4;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _showResult();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showResult() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ResultScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('คำนวณภาษี'),
        actions: [
          TextButton(
            onPressed: _showResult,
            child: const Text('ข้ามไปผลลัพธ์'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() => _currentPage = page);
              },
              children: [
                _IncomeStep(),
                _ExpenseStep(),
                _AllowanceStep(),
                _SummaryStep(onSubmit: _showResult),
              ],
            ),
          ),

          // Navigation buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final steps = ['รายได้', 'ค่าใช้จ่าย', 'ลดหย่อน', 'สรุป'];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index <= _currentPage;
          final isCurrent = index == _currentPage;

          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textHint.withOpacity(0.3),
                        ),
                      ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primary : AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textHint.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: isActive && !isCurrent
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : Text(
                                '${index + 1}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: isActive
                                      ? Colors.white
                                      : AppColors.textHint,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: index < _currentPage
                              ? AppColors.primary
                              : AppColors.textHint.withOpacity(0.3),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  steps[index],
                  style: AppTypography.bodySmall.copyWith(
                    color: isCurrent ? AppColors.primary : AppColors.textHint,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentPage > 0)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _previousPage,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('ย้อนกลับ'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            if (_currentPage > 0) const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: _currentPage == 0 ? 1 : 1,
              child: ElevatedButton.icon(
                onPressed: _nextPage,
                icon: Icon(
                  _currentPage < _totalPages - 1
                      ? Icons.arrow_forward
                      : Icons.check,
                ),
                label: Text(
                  _currentPage < _totalPages - 1 ? 'ถัดไป' : 'ดูผลลัพธ์',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 1: รายได้
class _IncomeStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TaxProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'รายได้ของคุณ',
                style: AppTypography.heading2,
              ).animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'กรอกรายได้ทั้งปี (ม.ค. - ธ.ค.)',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Salary input
              MoneyInputField(
                label: 'เงินเดือน / ค่าจ้าง',
                hint: 'ใส่รายได้ต่อปี',
                value: provider.incomeData.salary,
                onChanged: provider.setSalary,
                accentColor: AppColors.income,
                icon: Icons.work,
                helpText: 'รายได้ตามมาตรา 40(1) - เงินเดือน โบนัส ค่าล่วงเวลา',
                max: 10000000,
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

              const SizedBox(height: AppSpacing.lg),

              // Other income (expandable)
              _ExpandableSection(
                title: 'รายได้อื่นๆ (ถ้ามี)',
                icon: Icons.add_circle_outline,
                children: [
                  MoneyInputField(
                    label: 'รับจ้างทั่วไป / Freelance',
                    value: provider.incomeData.freelance,
                    onChanged: provider.setFreelance,
                    accentColor: AppColors.income,
                    icon: Icons.laptop,
                    helpText: 'รายได้ตามมาตรา 40(2)',
                    max: 5000000,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'ค้าขาย / ธุรกิจ',
                    value: provider.incomeData.merchant,
                    onChanged: provider.setMerchant,
                    accentColor: AppColors.income,
                    icon: Icons.store,
                    helpText: 'รายได้ตามมาตรา 40(8)',
                    max: 10000000,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'รายได้อื่นๆ',
                    value: provider.incomeData.otherIncome,
                    onChanged: provider.setOtherIncome,
                    accentColor: AppColors.income,
                    icon: Icons.more_horiz,
                    max: 5000000,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              // Total income summary
              _SummaryBox(
                title: 'รายได้รวมทั้งปี',
                value: provider.totalIncome,
                color: AppColors.income,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Step 2: ค่าใช้จ่าย (แสดงอัตโนมัติ)
class _ExpenseStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TaxProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ค่าใช้จ่ายที่หักได้',
                style: AppTypography.heading2,
              ).animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'ระบบคำนวณให้อัตโนมัติตามประเภทรายได้',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Info card about expense deduction
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.info.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.info),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'หลักเกณฑ์การหักค่าใช้จ่าย',
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ExpenseRuleItem(
                      title: 'เงินเดือน / ค่าจ้าง',
                      rule: 'หักได้ 50% ไม่เกิน 100,000 บาท',
                    ),
                    _ExpenseRuleItem(
                      title: 'รับจ้างทั่วไป',
                      rule: 'หักได้ 50% ไม่เกิน 100,000 บาท',
                    ),
                    _ExpenseRuleItem(
                      title: 'ค้าขาย / ธุรกิจ',
                      rule: 'หักได้ 60% (หรือตามจริง)',
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: AppSpacing.xl),

              // Expense breakdown
              _ExpenseBreakdownCard(
                salary: provider.incomeData.salary,
                freelance: provider.incomeData.freelance,
                merchant: provider.incomeData.merchant,
                totalExpense: provider.totalExpense,
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

              const SizedBox(height: AppSpacing.xl),

              // Summary
              _SummaryBox(
                title: 'ค่าใช้จ่ายที่หักได้',
                value: provider.totalExpense,
                color: AppColors.expense,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Step 3: ค่าลดหย่อน
class _AllowanceStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TaxProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ค่าลดหย่อนภาษี',
                style: AppTypography.heading2,
              ).animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'ยิ่งมีค่าลดหย่อนมาก ยิ่งเสียภาษีน้อย',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Personal allowance (fixed)
              _FixedAllowanceCard(
                title: 'ค่าลดหย่อนส่วนตัว',
                value: 60000,
                description: 'ได้ทุกคนโดยอัตโนมัติ',
                icon: Icons.person,
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: AppSpacing.lg),

              // Family allowances
              _ExpandableSection(
                title: 'ครอบครัว',
                icon: Icons.family_restroom,
                initiallyExpanded: true,
                children: [
                  MoneyInputField(
                    label: 'คู่สมรส (ไม่มีรายได้)',
                    value: provider.incomeData.spouseAllowance,
                    onChanged: provider.setSpouseAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.favorite,
                    helpText: 'หักได้ 60,000 บาท ถ้าคู่สมรสไม่มีรายได้',
                    max: 60000,
                    showSlider: false,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'บุตร',
                    value: provider.incomeData.childAllowance,
                    onChanged: provider.setChildAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.child_care,
                    helpText: 'คนละ 30,000 บาท (คนที่ 2 เป็นต้นไป 60,000)',
                    max: 300000,
                    showSlider: false,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'บิดา/มารดา',
                    value: provider.incomeData.parentAllowance,
                    onChanged: provider.setParentAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.elderly,
                    helpText: 'คนละ 30,000 บาท (อายุ 60+ ปี)',
                    max: 120000,
                    showSlider: false,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Insurance & Fund
              _ExpandableSection(
                title: 'ประกัน & กองทุน',
                icon: Icons.shield,
                children: [
                  MoneyInputField(
                    label: 'ประกันชีวิต / สุขภาพ',
                    value: provider.incomeData.insuranceAllowance,
                    onChanged: provider.setInsuranceAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.health_and_safety,
                    helpText: 'รวมกันไม่เกิน 100,000 บาท',
                    max: 100000,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'ประกันสังคม',
                    value: provider.incomeData.socialSecurityAllowance,
                    onChanged: provider.setSocialSecurityAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.security,
                    helpText: 'ตามที่จ่ายจริง สูงสุด 9,000 บาท',
                    max: 9000,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Other allowances
              _ExpandableSection(
                title: 'อื่นๆ',
                icon: Icons.more_horiz,
                children: [
                  MoneyInputField(
                    label: 'ดอกเบี้ยบ้าน',
                    value: provider.incomeData.housingLoanAllowance,
                    onChanged: provider.setHousingLoanAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.home,
                    helpText: 'ไม่เกิน 100,000 บาท',
                    max: 100000,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'เงินบริจาค',
                    value: provider.incomeData.donationAllowance,
                    onChanged: provider.setDonationAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.volunteer_activism,
                    helpText: 'ไม่เกิน 10% ของรายได้หลังหักค่าใช้จ่าย',
                    max: 500000,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MoneyInputField(
                    label: 'ค่าลดหย่อนอื่นๆ',
                    value: provider.incomeData.otherAllowance,
                    onChanged: provider.setOtherAllowance,
                    accentColor: AppColors.allowance,
                    icon: Icons.add,
                    max: 500000,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              // Summary
              _SummaryBox(
                title: 'ค่าลดหย่อนรวม',
                value: provider.totalAllowance,
                color: AppColors.allowance,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Step 4: สรุป
class _SummaryStep extends StatelessWidget {
  final VoidCallback onSubmit;

  const _SummaryStep({required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaxProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'สรุปการคำนวณ',
                style: AppTypography.heading2,
              ).animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'ตรวจสอบข้อมูลก่อนดูผลลัพธ์',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Tax summary card
              TaxSummaryCard(
                totalIncome: provider.totalIncome,
                totalExpense: provider.totalExpense,
                totalAllowance: provider.totalAllowance,
                netIncome: provider.netIncome,
                totalTax: provider.totalTax,
                effectiveRate: provider.effectiveRate,
              ).animate().fadeIn(delay: 100.ms).scale(
                    begin: const Offset(0.95, 0.95),
                  ),

              const SizedBox(height: AppSpacing.xl),

              // Tax bracket chart
              TaxBracketChart(
                netIncome: provider.netIncome,
                breakdown: provider.breakdown,
                totalTax: provider.totalTax,
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: AppSpacing.xl),

              // Save option
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bookmark_border, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'บันทึกการคำนวณ',
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'บันทึกไว้ดูภายหลัง',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: false,
                      onChanged: (value) {
                        if (value) {
                          provider.saveRecord();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('บันทึกแล้ว!')),
                          );
                        }
                      },
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============ Helper Widgets ============

class _ExpandableSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool initiallyExpanded;

  const _ExpandableSection({
    required this.title,
    required this.icon,
    required this.children,
    this.initiallyExpanded = false,
  });

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(widget.icon, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textHint,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(children: widget.children),
            ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String title;
  final double value;
  final Color color;

  const _SummaryBox({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            '${Formatters.currency(value)} บาท',
            style: AppTypography.numberMedium.copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseRuleItem extends StatelessWidget {
  final String title;
  final String rule;

  const _ExpenseRuleItem({
    required this.title,
    required this.rule,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTypography.bodySmall,
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: rule),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FixedAllowanceCard extends StatelessWidget {
  final String title;
  final double value;
  final String description;
  final IconData icon;

  const _FixedAllowanceCard({
    required this.title,
    required this.value,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.allowance.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.allowance.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.allowance.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: AppColors.allowance, size: 32),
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
                  ),
                ),
                Text(description, style: AppTypography.bodySmall),
              ],
            ),
          ),
          Text(
            '${Formatters.currency(value)} บาท',
            style: AppTypography.numberMedium.copyWith(
              color: AppColors.allowance,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseBreakdownCard extends StatelessWidget {
  final double salary;
  final double freelance;
  final double merchant;
  final double totalExpense;

  const _ExpenseBreakdownCard({
    required this.salary,
    required this.freelance,
    required this.merchant,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    final salaryExpense = (salary * 0.5).clamp(0, 100000);
    final freelanceExpense = (freelance * 0.5).clamp(0, 100000);
    final combinedExpense = (salaryExpense + freelanceExpense).clamp(0, 100000);
    final merchantExpense = merchant * 0.6;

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
            'รายละเอียดค่าใช้จ่าย',
            style: AppTypography.heading3,
          ),
          const SizedBox(height: AppSpacing.md),
          if (salary > 0 || freelance > 0)
            _ExpenseRow(
              label: 'เงินเดือน + รับจ้าง',
              calculation: '50% สูงสุด 100,000',
              value: combinedExpense,
            ),
          if (merchant > 0)
            _ExpenseRow(
              label: 'ค้าขาย',
              calculation: '60%',
              value: merchantExpense,
            ),
          const Divider(),
          _ExpenseRow(
            label: 'รวม',
            value: totalExpense,
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  final String label;
  final String? calculation;
  final double value;
  final bool isBold;

  const _ExpenseRow({
    required this.label,
    this.calculation,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (calculation != null)
                  Text(
                    calculation!,
                    style: AppTypography.bodySmall,
                  ),
              ],
            ),
          ),
          Text(
            '${Formatters.currency(value)} บาท',
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
