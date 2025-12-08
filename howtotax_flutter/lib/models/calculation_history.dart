/// Tax calculation history model for local storage
class CalculationHistory {
  final int? id;
  final int taxYear;
  final DateTime savedAt;
  final String? label;
  
  // Income inputs
  final double salary;
  final double freelance;
  final double merchant;
  
  // Computed values
  final double totalIncome;
  final double totalExpense;
  final double totalAllowance;
  final double netIncome;
  final double taxAmount;
  final double effectiveRate;

  CalculationHistory({
    this.id,
    required this.taxYear,
    required this.savedAt,
    this.label,
    required this.salary,
    required this.freelance,
    required this.merchant,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalAllowance,
    required this.netIncome,
    required this.taxAmount,
    required this.effectiveRate,
  });

  /// Create from database map
  factory CalculationHistory.fromMap(Map<String, dynamic> map) {
    return CalculationHistory(
      id: map['id'] as int?,
      taxYear: map['tax_year'] as int,
      savedAt: DateTime.parse(map['saved_at'] as String),
      label: map['label'] as String?,
      salary: map['salary'] as double,
      freelance: map['freelance'] as double,
      merchant: map['merchant'] as double,
      totalIncome: map['total_income'] as double,
      totalExpense: map['total_expense'] as double,
      totalAllowance: map['total_allowance'] as double,
      netIncome: map['net_income'] as double,
      taxAmount: map['tax_amount'] as double,
      effectiveRate: map['effective_rate'] as double,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tax_year': taxYear,
      'saved_at': savedAt.toIso8601String(),
      'label': label,
      'salary': salary,
      'freelance': freelance,
      'merchant': merchant,
      'total_income': totalIncome,
      'total_expense': totalExpense,
      'total_allowance': totalAllowance,
      'net_income': netIncome,
      'tax_amount': taxAmount,
      'effective_rate': effectiveRate,
    };
  }

  /// Copy with new values
  CalculationHistory copyWith({
    int? id,
    int? taxYear,
    DateTime? savedAt,
    String? label,
    double? salary,
    double? freelance,
    double? merchant,
    double? totalIncome,
    double? totalExpense,
    double? totalAllowance,
    double? netIncome,
    double? taxAmount,
    double? effectiveRate,
  }) {
    return CalculationHistory(
      id: id ?? this.id,
      taxYear: taxYear ?? this.taxYear,
      savedAt: savedAt ?? this.savedAt,
      label: label ?? this.label,
      salary: salary ?? this.salary,
      freelance: freelance ?? this.freelance,
      merchant: merchant ?? this.merchant,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      totalAllowance: totalAllowance ?? this.totalAllowance,
      netIncome: netIncome ?? this.netIncome,
      taxAmount: taxAmount ?? this.taxAmount,
      effectiveRate: effectiveRate ?? this.effectiveRate,
    );
  }

  @override
  String toString() {
    return 'CalculationHistory(id: $id, taxYear: $taxYear, tax: $taxAmount)';
  }
}
