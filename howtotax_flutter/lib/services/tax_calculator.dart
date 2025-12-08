import '../models/tax_bracket.dart';

/// Tax calculation service - migrated from React TaxCalculation.js
class TaxCalculator {
  /// Calculate net income (เงินได้สุทธิ)
  /// Net Income = Income - Expense - Allowance
  static double calculateNetIncome({
    required double income,
    required double expense,
    required double allowance,
  }) {
    return (income - expense - allowance).clamp(0, double.infinity);
  }

  /// Calculate expense deduction (ค่าใช้จ่าย)
  /// - Salary + Freelance: 50% (max 100,000)
  /// - Merchant: 60%
  static double calculateExpense({
    required double salary,
    required double freelance,
    required double merchant,
  }) {
    // 40(1)(2) - Salary & Freelance: 50% capped at 100,000
    final expense40_1_2 = ((salary + freelance) * 0.5).clamp(0.0, 100000.0);
    // 40(8) - Merchant: 60%
    final expense40_8 = merchant * 0.6;
    return expense40_1_2 + expense40_8;
  }

  /// Calculate total tax based on net income and tax brackets
  static double calculateTax({
    required double netIncome,
    List<TaxBracket> brackets = thaiTaxBrackets,
  }) {
    double sumTax = 0;
    double remainingIncome = netIncome;

    for (final bracket in brackets) {
      if (remainingIncome <= 0) break;
      
      final bracketRange = bracket.maxNetIncome - bracket.minNetIncome;
      final incomeInBracket = remainingIncome.clamp(0.0, bracketRange);
      sumTax += incomeInBracket * bracket.taxRate;
      remainingIncome -= bracketRange;
    }

    return sumTax;
  }

  /// Calculate effective tax rate as percentage
  static double calculateEffectiveRate({
    required double tax,
    required double income,
  }) {
    if (income <= 0) return 0;
    return (tax / income) * 100;
  }

  /// Get the highest tax bracket that applies to the net income
  static TaxBracket? getActiveBracket(double netIncome) {
    for (int i = thaiTaxBrackets.length - 1; i >= 0; i--) {
      if (netIncome > thaiTaxBrackets[i].minNetIncome) {
        return thaiTaxBrackets[i];
      }
    }
    return thaiTaxBrackets.first;
  }
}
