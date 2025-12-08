import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/income_data.dart';
import '../models/tax_bracket.dart';
import '../services/tax_calculation_service.dart';
import '../services/storage_service.dart';

/// Provider สำหรับจัดการ State ของการคำนวณภาษี
class TaxProvider extends ChangeNotifier {
  // Current income data
  IncomeData _incomeData = IncomeData(id: const Uuid().v4());

  // Tax calculation result
  TaxCalculationResult? _result;

  // Saved records
  List<IncomeData> _savedRecords = [];

  // Loading states
  bool _isLoading = false;
  bool _isSaving = false;

  // Current step for wizard
  int _currentStep = 0;

  // Getters
  IncomeData get incomeData => _incomeData;
  TaxCalculationResult? get result => _result;
  List<IncomeData> get savedRecords => _savedRecords;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  int get currentStep => _currentStep;

  // Quick access to calculations
  double get totalIncome => _incomeData.totalIncome;
  double get totalExpense => _incomeData.totalExpenseDeduction;
  double get totalAllowance => _incomeData.totalAllowance;
  double get netIncome => _incomeData.netIncome;
  double get totalTax => _result?.totalTax ?? 0;
  double get effectiveRate => _result?.effectiveRate ?? 0;
  List<BracketDetail> get breakdown => _result?.breakdown ?? [];

  /// Initialize provider
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load saved records
      _savedRecords = StorageService.getAllIncomeData();

      // Load latest or create new
      final latest = StorageService.getLatestIncomeData();
      if (latest != null) {
        _incomeData = latest;
      }

      // Calculate tax
      _calculateTax();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calculate tax from current income data
  void _calculateTax() {
    _result = TaxCalculationService.calculate(_incomeData);
    notifyListeners();
  }

  // ============ Income Setters ============

  /// Set salary
  void setSalary(double value) {
    _incomeData = _incomeData.copyWith(salary: value);
    _calculateTax();
  }

  /// Set freelance income
  void setFreelance(double value) {
    _incomeData = _incomeData.copyWith(freelance: value);
    _calculateTax();
  }

  /// Set merchant income
  void setMerchant(double value) {
    _incomeData = _incomeData.copyWith(merchant: value);
    _calculateTax();
  }

  /// Set other income
  void setOtherIncome(double value) {
    _incomeData = _incomeData.copyWith(otherIncome: value);
    _calculateTax();
  }

  // ============ Allowance Setters ============

  /// Set spouse allowance
  void setSpouseAllowance(double value) {
    _incomeData = _incomeData.copyWith(spouseAllowance: value);
    _calculateTax();
  }

  /// Set child allowance
  void setChildAllowance(double value) {
    _incomeData = _incomeData.copyWith(childAllowance: value);
    _calculateTax();
  }

  /// Set parent allowance
  void setParentAllowance(double value) {
    _incomeData = _incomeData.copyWith(parentAllowance: value);
    _calculateTax();
  }

  /// Set insurance allowance
  void setInsuranceAllowance(double value) {
    _incomeData = _incomeData.copyWith(insuranceAllowance: value);
    _calculateTax();
  }

  /// Set social security allowance
  void setSocialSecurityAllowance(double value) {
    _incomeData = _incomeData.copyWith(socialSecurityAllowance: value);
    _calculateTax();
  }

  /// Set housing loan allowance
  void setHousingLoanAllowance(double value) {
    _incomeData = _incomeData.copyWith(housingLoanAllowance: value);
    _calculateTax();
  }

  /// Set donation allowance
  void setDonationAllowance(double value) {
    _incomeData = _incomeData.copyWith(donationAllowance: value);
    _calculateTax();
  }

  /// Set other allowance
  void setOtherAllowance(double value) {
    _incomeData = _incomeData.copyWith(otherAllowance: value);
    _calculateTax();
  }

  // ============ Record Management ============

  /// Save current calculation
  Future<String> saveRecord({String? name}) async {
    _isSaving = true;
    notifyListeners();

    try {
      final dataToSave = _incomeData.copyWith(
        name: name ?? 'การคำนวณ ${DateTime.now().toString().substring(0, 16)}',
        updatedAt: DateTime.now(),
      );

      final id = await StorageService.saveIncomeData(dataToSave);

      // Refresh saved records
      _savedRecords = StorageService.getAllIncomeData();

      return id;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Load a saved record
  void loadRecord(String id) {
    final record = StorageService.getIncomeData(id);
    if (record != null) {
      _incomeData = record;
      _calculateTax();
    }
  }

  /// Delete a saved record
  Future<void> deleteRecord(String id) async {
    await StorageService.deleteIncomeData(id);
    _savedRecords = StorageService.getAllIncomeData();
    notifyListeners();
  }

  /// Create new calculation
  void newCalculation() {
    _incomeData = IncomeData(id: const Uuid().v4());
    _calculateTax();
    _currentStep = 0;
    notifyListeners();
  }

  /// Reset all values
  void reset() {
    _incomeData = IncomeData(id: const Uuid().v4());
    _calculateTax();
    _currentStep = 0;
  }

  // ============ Navigation ============

  /// Set current step
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  /// Go to next step
  void nextStep() {
    _currentStep++;
    notifyListeners();
  }

  /// Go to previous step
  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ============ Quick Calculations ============

  /// Calculate simple tax (salary only)
  TaxCalculationResult calculateSimple(double salary) {
    return TaxCalculationService.calculateSimple(salary: salary);
  }

  /// Get tax suggestions
  List<TaxSuggestion> getSuggestions() {
    if (_result == null) return [];
    return TaxCalculationService.getSuggestions(_result!);
  }

  /// Check if should file tax
  bool get shouldFileTax =>
      TaxCalculationService.shouldFileTax(_incomeData.totalIncome);

  /// Set name for current calculation
  void setName(String name) {
    _incomeData = _incomeData.copyWith(name: name);
    notifyListeners();
  }

  /// Set tax year
  void setTaxYear(int year) {
    _incomeData = _incomeData.copyWith(taxYear: year);
    _calculateTax();
  }
}
