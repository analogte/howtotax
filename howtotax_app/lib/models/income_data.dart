import 'package:hive/hive.dart';

part 'income_data.g.dart';

/// ประเภทเงินได้ตามมาตรา 40
enum IncomeType {
  salary,      // เงินเดือน (40(1))
  freelance,   // รับจ้าง (40(2))
  merchant,    // ค้าขาย (40(8))
  rental,      // ค่าเช่า (40(5))
  dividend,    // เงินปันผล (40(4))
  other,       // อื่นๆ
}

/// ข้อมูลรายได้
@HiveType(typeId: 0)
class IncomeData extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double salary;

  @HiveField(3)
  double freelance;

  @HiveField(4)
  double merchant;

  @HiveField(5)
  double otherIncome;

  @HiveField(6)
  double personalAllowance;

  @HiveField(7)
  double spouseAllowance;

  @HiveField(8)
  double childAllowance;

  @HiveField(9)
  double parentAllowance;

  @HiveField(10)
  double insuranceAllowance;

  @HiveField(11)
  double socialSecurityAllowance;

  @HiveField(12)
  double housingLoanAllowance;

  @HiveField(13)
  double donationAllowance;

  @HiveField(14)
  double otherAllowance;

  @HiveField(15)
  DateTime createdAt;

  @HiveField(16)
  DateTime updatedAt;

  @HiveField(17)
  int taxYear;

  IncomeData({
    required this.id,
    this.name = 'การคำนวณของฉัน',
    this.salary = 0,
    this.freelance = 0,
    this.merchant = 0,
    this.otherIncome = 0,
    this.personalAllowance = 60000, // ค่าลดหย่อนส่วนตัว 60,000 บาท (คงที่)
    this.spouseAllowance = 0,
    this.childAllowance = 0,
    this.parentAllowance = 0,
    this.insuranceAllowance = 0,
    this.socialSecurityAllowance = 0,
    this.housingLoanAllowance = 0,
    this.donationAllowance = 0,
    this.otherAllowance = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? taxYear,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        taxYear = taxYear ?? DateTime.now().year;

  /// รายได้รวมทั้งหมด
  double get totalIncome => salary + freelance + merchant + otherIncome;

  /// ค่าใช้จ่ายหักได้ (ตามประเภทเงินได้)
  double get totalExpenseDeduction {
    // เงินเดือน: หักได้ 50% ไม่เกิน 100,000 บาท
    final salaryDeduction = (salary * 0.5).clamp(0, 100000);

    // รับจ้าง (40(2)): หักได้ 50% ไม่เกิน 100,000 บาท
    final freelanceDeduction = (freelance * 0.5).clamp(0, 100000);

    // ค้าขาย (40(8)): หักได้ 60%
    final merchantDeduction = merchant * 0.6;

    // รายได้อื่นๆ: หักได้ 50% ไม่เกิน 100,000 บาท
    final otherDeduction = (otherIncome * 0.5).clamp(0, 100000);

    // รวมค่าใช้จ่าย (เงินเดือน + รับจ้าง รวมกันไม่เกิน 100,000)
    final salaryAndFreelanceDeduction =
        (salaryDeduction + freelanceDeduction).clamp(0, 100000);

    return salaryAndFreelanceDeduction + merchantDeduction + otherDeduction;
  }

  /// ค่าลดหย่อนรวมทั้งหมด
  double get totalAllowance =>
      personalAllowance +
      spouseAllowance +
      childAllowance +
      parentAllowance +
      insuranceAllowance +
      socialSecurityAllowance +
      housingLoanAllowance +
      donationAllowance +
      otherAllowance;

  /// เงินได้สุทธิ
  double get netIncome {
    final net = totalIncome - totalExpenseDeduction - totalAllowance;
    return net > 0 ? net : 0;
  }

  /// คัดลอกข้อมูล
  IncomeData copyWith({
    String? id,
    String? name,
    double? salary,
    double? freelance,
    double? merchant,
    double? otherIncome,
    double? personalAllowance,
    double? spouseAllowance,
    double? childAllowance,
    double? parentAllowance,
    double? insuranceAllowance,
    double? socialSecurityAllowance,
    double? housingLoanAllowance,
    double? donationAllowance,
    double? otherAllowance,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? taxYear,
  }) {
    return IncomeData(
      id: id ?? this.id,
      name: name ?? this.name,
      salary: salary ?? this.salary,
      freelance: freelance ?? this.freelance,
      merchant: merchant ?? this.merchant,
      otherIncome: otherIncome ?? this.otherIncome,
      personalAllowance: personalAllowance ?? this.personalAllowance,
      spouseAllowance: spouseAllowance ?? this.spouseAllowance,
      childAllowance: childAllowance ?? this.childAllowance,
      parentAllowance: parentAllowance ?? this.parentAllowance,
      insuranceAllowance: insuranceAllowance ?? this.insuranceAllowance,
      socialSecurityAllowance:
          socialSecurityAllowance ?? this.socialSecurityAllowance,
      housingLoanAllowance: housingLoanAllowance ?? this.housingLoanAllowance,
      donationAllowance: donationAllowance ?? this.donationAllowance,
      otherAllowance: otherAllowance ?? this.otherAllowance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      taxYear: taxYear ?? this.taxYear,
    );
  }

  /// แปลงเป็น Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'salary': salary,
      'freelance': freelance,
      'merchant': merchant,
      'otherIncome': otherIncome,
      'personalAllowance': personalAllowance,
      'spouseAllowance': spouseAllowance,
      'childAllowance': childAllowance,
      'parentAllowance': parentAllowance,
      'insuranceAllowance': insuranceAllowance,
      'socialSecurityAllowance': socialSecurityAllowance,
      'housingLoanAllowance': housingLoanAllowance,
      'donationAllowance': donationAllowance,
      'otherAllowance': otherAllowance,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'taxYear': taxYear,
    };
  }

  /// สร้างจาก Map
  factory IncomeData.fromJson(Map<String, dynamic> json) {
    return IncomeData(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'การคำนวณของฉัน',
      salary: (json['salary'] as num?)?.toDouble() ?? 0,
      freelance: (json['freelance'] as num?)?.toDouble() ?? 0,
      merchant: (json['merchant'] as num?)?.toDouble() ?? 0,
      otherIncome: (json['otherIncome'] as num?)?.toDouble() ?? 0,
      personalAllowance: (json['personalAllowance'] as num?)?.toDouble() ?? 60000,
      spouseAllowance: (json['spouseAllowance'] as num?)?.toDouble() ?? 0,
      childAllowance: (json['childAllowance'] as num?)?.toDouble() ?? 0,
      parentAllowance: (json['parentAllowance'] as num?)?.toDouble() ?? 0,
      insuranceAllowance: (json['insuranceAllowance'] as num?)?.toDouble() ?? 0,
      socialSecurityAllowance:
          (json['socialSecurityAllowance'] as num?)?.toDouble() ?? 0,
      housingLoanAllowance:
          (json['housingLoanAllowance'] as num?)?.toDouble() ?? 0,
      donationAllowance: (json['donationAllowance'] as num?)?.toDouble() ?? 0,
      otherAllowance: (json['otherAllowance'] as num?)?.toDouble() ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      taxYear: json['taxYear'] as int?,
    );
  }
}
