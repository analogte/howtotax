import 'package:intl/intl.dart';

/// Utility class สำหรับ format ข้อมูล
class Formatters {
  /// Format currency (Thai Baht)
  static String currency(double value, {bool showDecimal = false}) {
    final format = showDecimal
        ? NumberFormat('#,##0.00', 'th_TH')
        : NumberFormat('#,##0', 'th_TH');
    return format.format(value);
  }

  /// Format currency with unit
  static String currencyWithUnit(double value, {bool showDecimal = false}) {
    return '${currency(value, showDecimal: showDecimal)} บาท';
  }

  /// Format compact currency (e.g., 1.5M, 500K)
  static String currencyCompact(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  /// Format percentage
  static String percentage(double value, {int decimals = 2}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  /// Format date
  static String date(DateTime date) {
    final thaiMonths = [
      '',
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.'
    ];
    return '${date.day} ${thaiMonths[date.month]} ${date.year + 543}';
  }

  /// Format date and time
  static String dateTime(DateTime dateTime) {
    final dateStr = date(dateTime);
    final timeStr = DateFormat('HH:mm').format(dateTime);
    return '$dateStr $timeStr น.';
  }

  /// Format relative time (e.g., "2 ชั่วโมงที่แล้ว")
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inDays > 30) {
      return date(dateTime);
    } else if (diff.inDays > 0) {
      return '${diff.inDays} วันที่แล้ว';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} ชั่วโมงที่แล้ว';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} นาทีที่แล้ว';
    } else {
      return 'เมื่อสักครู่';
    }
  }

  /// Format tax year (Buddhist Era)
  static String taxYear(int year) {
    return 'ปีภาษี ${year + 543}';
  }

  /// Parse currency string to double
  static double parseCurrency(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Format number with Thai unit prefix
  static String thaiNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)} ล้านบาท';
    } else if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(1)} แสนบาท';
    } else if (value >= 10000) {
      return '${(value / 10000).toStringAsFixed(1)} หมื่นบาท';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)} พันบาท';
    }
    return '${value.toStringAsFixed(0)} บาท';
  }

  /// Format income type name
  static String incomeTypeName(String type) {
    switch (type) {
      case 'salary':
        return 'เงินเดือน';
      case 'freelance':
        return 'รับจ้าง';
      case 'merchant':
        return 'ค้าขาย';
      case 'rental':
        return 'ค่าเช่า';
      case 'dividend':
        return 'เงินปันผล';
      default:
        return 'อื่นๆ';
    }
  }

  /// Format allowance type name
  static String allowanceTypeName(String type) {
    switch (type) {
      case 'personal':
        return 'ค่าลดหย่อนส่วนตัว';
      case 'spouse':
        return 'คู่สมรส';
      case 'child':
        return 'บุตร';
      case 'parent':
        return 'บิดามารดา';
      case 'insurance':
        return 'ประกันชีวิต';
      case 'socialSecurity':
        return 'ประกันสังคม';
      case 'housingLoan':
        return 'ดอกเบี้ยบ้าน';
      case 'donation':
        return 'บริจาค';
      default:
        return 'อื่นๆ';
    }
  }
}

/// Extension for double formatting
extension DoubleFormatting on double {
  String toCurrency({bool showDecimal = false}) =>
      Formatters.currency(this, showDecimal: showDecimal);

  String toCurrencyWithUnit({bool showDecimal = false}) =>
      Formatters.currencyWithUnit(this, showDecimal: showDecimal);

  String toPercentage({int decimals = 2}) =>
      Formatters.percentage(this, decimals: decimals);

  String toThaiNumber() => Formatters.thaiNumber(this);
}

/// Extension for DateTime formatting
extension DateTimeFormatting on DateTime {
  String toThaiDate() => Formatters.date(this);

  String toThaiDateTime() => Formatters.dateTime(this);

  String toRelativeTime() => Formatters.relativeTime(this);
}
