import '../models/tax_bracket.dart';
import '../models/income_data.dart';

/// Service สำหรับคำนวณภาษี
class TaxCalculationService {
  /// คำนวณภาษีจากข้อมูลรายได้
  static TaxCalculationResult calculate(IncomeData data) {
    final totalIncome = data.totalIncome;
    final totalExpense = data.totalExpenseDeduction;
    final totalAllowance = data.totalAllowance;
    final netIncome = data.netIncome;
    final totalTax = ThaiTaxBrackets.calculateTotalTax(netIncome);
    final effectiveRate =
        ThaiTaxBrackets.calculateEffectiveRate(netIncome, totalTax);
    final breakdown = ThaiTaxBrackets.getBreakdown(netIncome);
    final currentBracket = ThaiTaxBrackets.findBracket(netIncome);

    return TaxCalculationResult(
      totalIncome: totalIncome,
      totalExpenseDeduction: totalExpense,
      totalAllowance: totalAllowance,
      netIncome: netIncome,
      totalTax: totalTax,
      effectiveRate: effectiveRate,
      breakdown: breakdown,
      currentBracket: currentBracket,
      taxYear: data.taxYear,
    );
  }

  /// คำนวณภาษีอย่างง่าย (เฉพาะเงินเดือน)
  static TaxCalculationResult calculateSimple({
    required double salary,
    double personalAllowance = 60000,
    double socialSecurity = 0,
    int? taxYear,
  }) {
    // ค่าใช้จ่าย: หักได้ 50% ไม่เกิน 100,000 บาท
    final expense = (salary * 0.5).clamp(0, 100000);

    // เงินได้สุทธิ
    final netIncome = salary - expense - personalAllowance - socialSecurity;
    final adjustedNet = netIncome > 0 ? netIncome : 0;

    // คำนวณภาษี
    final totalTax = ThaiTaxBrackets.calculateTotalTax(adjustedNet);
    final effectiveRate =
        ThaiTaxBrackets.calculateEffectiveRate(adjustedNet, totalTax);
    final breakdown = ThaiTaxBrackets.getBreakdown(adjustedNet);
    final currentBracket = ThaiTaxBrackets.findBracket(adjustedNet);

    return TaxCalculationResult(
      totalIncome: salary,
      totalExpenseDeduction: expense,
      totalAllowance: personalAllowance + socialSecurity,
      netIncome: adjustedNet,
      totalTax: totalTax,
      effectiveRate: effectiveRate,
      breakdown: breakdown,
      currentBracket: currentBracket,
      taxYear: taxYear ?? DateTime.now().year,
    );
  }

  /// คำนวณภาษีต่อเดือน
  static double calculateMonthlyTax(double yearlyTax) {
    return yearlyTax / 12;
  }

  /// คำนวณเงินที่ได้รับหลังหักภาษี (ต่อปี)
  static double calculateNetIncomeAfterTax(double totalIncome, double tax) {
    return totalIncome - tax;
  }

  /// คำนวณเงินที่ได้รับหลังหักภาษี (ต่อเดือน)
  static double calculateMonthlyNetIncome(double totalIncome, double tax) {
    return (totalIncome - tax) / 12;
  }

  /// ตรวจสอบว่าต้องยื่นภาษีหรือไม่
  static bool shouldFileTax(double totalIncome) {
    // รายได้เกิน 120,000 บาท/ปี ต้องยื่นภาษี (กรณีโสด)
    // รายได้เกิน 220,000 บาท/ปี ต้องยื่นภาษี (กรณีสมรส)
    return totalIncome > 120000;
  }

  /// แนะนำการวางแผนภาษี
  static List<TaxSuggestion> getSuggestions(TaxCalculationResult result) {
    List<TaxSuggestion> suggestions = [];

    // แนะนำเกี่ยวกับค่าลดหย่อน
    if (result.totalAllowance < 100000) {
      suggestions.add(TaxSuggestion(
        title: 'เพิ่มค่าลดหย่อน',
        description:
            'คุณยังสามารถเพิ่มค่าลดหย่อนได้อีก เช่น ประกันชีวิต, กองทุน RMF/SSF',
        potentialSaving: result.currentBracket != null
            ? 100000 * (result.currentBracket!.rate / 100)
            : 0,
        icon: 'savings',
      ));
    }

    // แนะนำเกี่ยวกับกองทุน
    if (result.totalIncome > 500000) {
      suggestions.add(TaxSuggestion(
        title: 'ลงทุนในกองทุน SSF/RMF',
        description: 'กองทุนเพื่อการออมระยะยาว ช่วยลดภาษีได้สูงสุด 30% ของรายได้',
        potentialSaving: result.totalIncome * 0.3 * 0.15,
        icon: 'trending_up',
      ));
    }

    // แนะนำเกี่ยวกับการบริจาค
    if (result.effectiveRate > 10) {
      suggestions.add(TaxSuggestion(
        title: 'บริจาคเพื่อการศึกษา',
        description: 'บริจาคให้สถาบันการศึกษา หักภาษีได้ 2 เท่า',
        potentialSaving: 10000 * 2 * (result.currentBracket?.rate ?? 0) / 100,
        icon: 'school',
      ));
    }

    return suggestions;
  }
}

/// ผลลัพธ์การคำนวณภาษี
class TaxCalculationResult {
  final double totalIncome;
  final double totalExpenseDeduction;
  final double totalAllowance;
  final double netIncome;
  final double totalTax;
  final double effectiveRate;
  final List<BracketDetail> breakdown;
  final TaxBracket? currentBracket;
  final int taxYear;

  const TaxCalculationResult({
    required this.totalIncome,
    required this.totalExpenseDeduction,
    required this.totalAllowance,
    required this.netIncome,
    required this.totalTax,
    required this.effectiveRate,
    required this.breakdown,
    required this.currentBracket,
    required this.taxYear,
  });

  /// ภาษีต่อเดือน
  double get monthlyTax => totalTax / 12;

  /// เงินได้หลังหักภาษีต่อเดือน
  double get monthlyNetIncome => (totalIncome - totalTax) / 12;

  /// สรุปข้อความ
  String get summary {
    if (totalTax == 0) {
      return 'คุณไม่ต้องเสียภาษี เนื่องจากเงินได้สุทธิไม่เกิน 150,000 บาท';
    }
    return 'คุณต้องเสียภาษี ${_formatCurrency(totalTax)} บาท (${effectiveRate.toStringAsFixed(2)}% ของเงินได้สุทธิ)';
  }

  String _formatCurrency(double value) {
    return value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

/// คำแนะนำการวางแผนภาษี
class TaxSuggestion {
  final String title;
  final String description;
  final double potentialSaving;
  final String icon;

  const TaxSuggestion({
    required this.title,
    required this.description,
    required this.potentialSaving,
    required this.icon,
  });
}
