import 'package:flutter/foundation.dart';
import '../models/tax_bracket.dart';
import '../services/tax_calculator.dart';

/// State management for tax calculation
/// Uses ChangeNotifier for Provider pattern
class TaxState extends ChangeNotifier {
  // Income inputs
  double _salary = 300000;
  double _freelance = 50000;
  double _merchant = 50000;

  // Allowance input
  double _allowance = 60000; // ค่าลดหย่อนส่วนตัว (ขั้นต่ำ 60,000)

  // Getters for inputs
  double get salary => _salary;
  double get freelance => _freelance;
  double get merchant => _merchant;
  double get allowance => _allowance;

  // Computed: Total income
  double get totalIncome => _salary + _freelance + _merchant;

  // Computed: Expense deduction
  double get expense => TaxCalculator.calculateExpense(
        salary: _salary,
        freelance: _freelance,
        merchant: _merchant,
      );

  // Computed: Expense breakdown
  double get expense40_1_2 => ((_salary + _freelance) * 0.5).clamp(0.0, 100000.0);
  double get expense40_8 => _merchant * 0.6;

  // Computed: Net income
  double get netIncome => TaxCalculator.calculateNetIncome(
        income: totalIncome,
        expense: expense,
        allowance: _allowance,
      );

  // Computed: Tax amount
  double get tax => TaxCalculator.calculateTax(netIncome: netIncome);

  // Computed: Effective tax rate
  double get effectiveRate => TaxCalculator.calculateEffectiveRate(
        tax: tax,
        income: totalIncome,
      );

  // Computed: Active tax bracket
  TaxBracket get activeBracket =>
      TaxCalculator.getActiveBracket(netIncome) ?? thaiTaxBrackets.first;

  // Setters with notification
  void setSalary(double value) {
    _salary = value.clamp(0, 10000000);
    notifyListeners();
  }

  void setFreelance(double value) {
    _freelance = value.clamp(0, 10000000);
    notifyListeners();
  }

  void setMerchant(double value) {
    _merchant = value.clamp(0, 10000000);
    notifyListeners();
  }

  void setAllowance(double value) {
    // Minimum 60,000 (ค่าลดหย่อนส่วนตัว)
    _allowance = value.clamp(60000, totalIncome - expense);
    notifyListeners();
  }

  /// Reset all values to defaults
  void reset() {
    _salary = 300000;
    _freelance = 50000;
    _merchant = 50000;
    _allowance = 60000;
    notifyListeners();
  }

  /// Format number with Thai comma separator
  String formatNumber(double value) {
    return value.round().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}
