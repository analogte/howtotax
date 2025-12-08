import 'package:share_plus/share_plus.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Share service for sharing tax calculation results
class ShareService {
  /// Share tax summary as text
  static Future<void> shareText({
    required double totalIncome,
    required double expense,
    required double allowance,
    required double netIncome,
    required double tax,
    required double effectiveRate,
    required int taxYear,
  }) async {
    final text = '''
📊 สรุปภาษีเงินได้ ปี $taxYear

💰 รายได้รวม: ฿${_formatNumber(totalIncome.round())}
📉 หักค่าใช้จ่าย: ฿${_formatNumber(expense.round())}
🎁 หักค่าลดหย่อน: ฿${_formatNumber(allowance.round())}
━━━━━━━━━━━━━━━━━
📌 เงินได้สุทธิ: ฿${_formatNumber(netIncome.round())}
🧾 ภาษีที่ต้องจ่าย: ฿${_formatNumber(tax.round())}
   (${effectiveRate.toStringAsFixed(1)}% ของรายได้)

คำนวณโดย แอป "ภาษีเรื่องง่าย" 📱
''';

    await Share.share(
      text,
      subject: 'สรุปภาษีเงินได้ ปี $taxYear',
    );
  }

  /// Share PDF file
  static Future<void> sharePdfFile(Uint8List pdfBytes, {String? filename}) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/${filename ?? 'tax_summary.pdf'}');
    await file.writeAsBytes(pdfBytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'สรุปภาษีเงินได้บุคคลธรรมดา - จากแอป "ภาษีเรื่องง่าย"',
    );
  }

  /// Quick share with just the tax amount
  static Future<void> shareQuickResult({
    required double tax,
    required double effectiveRate,
    required int taxYear,
  }) async {
    final text = '''
🧾 ภาษีที่ต้องจ่ายปี $taxYear

฿${_formatNumber(tax.round())} บาท
(${effectiveRate.toStringAsFixed(1)}% ของรายได้)

#ภาษีเรื่องง่าย #คำนวณภาษี
''';

    await Share.share(text);
  }

  static String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
