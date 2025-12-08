/// ขั้นบันไดภาษีเงินได้บุคคลธรรมดา (ประเทศไทย)
class TaxBracket {
  final double minIncome;
  final double maxIncome;
  final double rate; // เปอร์เซ็นต์ (0-100)
  final String description;

  const TaxBracket({
    required this.minIncome,
    required this.maxIncome,
    required this.rate,
    required this.description,
  });

  /// คำนวณภาษีในขั้นนี้
  double calculateTax(double netIncome) {
    if (netIncome <= minIncome) return 0;

    final taxableInBracket = (netIncome > maxIncome ? maxIncome : netIncome) - minIncome;
    return taxableInBracket * (rate / 100);
  }

  /// ภาษีสูงสุดที่เป็นไปได้ในขั้นนี้
  double get maxTaxInBracket => (maxIncome - minIncome) * (rate / 100);
}

/// ขั้นบันไดภาษีไทย 2567 (ปีภาษี 2024)
class ThaiTaxBrackets {
  static const List<TaxBracket> brackets = [
    TaxBracket(
      minIncome: 0,
      maxIncome: 150000,
      rate: 0,
      description: 'ยกเว้นภาษี',
    ),
    TaxBracket(
      minIncome: 150000,
      maxIncome: 300000,
      rate: 5,
      description: 'อัตรา 5%',
    ),
    TaxBracket(
      minIncome: 300000,
      maxIncome: 500000,
      rate: 10,
      description: 'อัตรา 10%',
    ),
    TaxBracket(
      minIncome: 500000,
      maxIncome: 750000,
      rate: 15,
      description: 'อัตรา 15%',
    ),
    TaxBracket(
      minIncome: 750000,
      maxIncome: 1000000,
      rate: 20,
      description: 'อัตรา 20%',
    ),
    TaxBracket(
      minIncome: 1000000,
      maxIncome: 2000000,
      rate: 25,
      description: 'อัตรา 25%',
    ),
    TaxBracket(
      minIncome: 2000000,
      maxIncome: 5000000,
      rate: 30,
      description: 'อัตรา 30%',
    ),
    TaxBracket(
      minIncome: 5000000,
      maxIncome: double.infinity,
      rate: 35,
      description: 'อัตรา 35%',
    ),
  ];

  /// คำนวณภาษีทั้งหมดจากเงินได้สุทธิ
  static double calculateTotalTax(double netIncome) {
    double totalTax = 0;
    for (final bracket in brackets) {
      totalTax += bracket.calculateTax(netIncome);
    }
    return totalTax;
  }

  /// คำนวณอัตราภาษีที่แท้จริง (Effective Tax Rate)
  static double calculateEffectiveRate(double netIncome, double totalTax) {
    if (netIncome <= 0) return 0;
    return (totalTax / netIncome) * 100;
  }

  /// หาขั้นภาษีที่เงินได้ตกอยู่
  static TaxBracket? findBracket(double netIncome) {
    for (final bracket in brackets) {
      if (netIncome > bracket.minIncome && netIncome <= bracket.maxIncome) {
        return bracket;
      }
    }
    return brackets.last;
  }

  /// รายละเอียดภาษีแต่ละขั้น
  static List<BracketDetail> getBreakdown(double netIncome) {
    List<BracketDetail> breakdown = [];

    for (final bracket in brackets) {
      final tax = bracket.calculateTax(netIncome);
      if (tax > 0 || bracket.rate == 0 && netIncome > 0) {
        final taxableAmount = netIncome > bracket.minIncome
            ? (netIncome > bracket.maxIncome ? bracket.maxIncome : netIncome) - bracket.minIncome
            : 0.0;

        breakdown.add(BracketDetail(
          bracket: bracket,
          taxableAmount: taxableAmount > 0 ? taxableAmount : 0,
          taxAmount: tax,
        ));
      }

      if (netIncome <= bracket.maxIncome) break;
    }

    return breakdown;
  }
}

/// รายละเอียดภาษีในแต่ละขั้น
class BracketDetail {
  final TaxBracket bracket;
  final double taxableAmount;
  final double taxAmount;

  const BracketDetail({
    required this.bracket,
    required this.taxableAmount,
    required this.taxAmount,
  });
}
