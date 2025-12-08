import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/calculation_history.dart';

/// PDF Export Service for tax calculation results
class PdfExportService {
  /// Generate PDF document with tax calculation summary
  static Future<Uint8List> generateTaxSummaryPdf({
    required double salary,
    required double freelance,
    required double merchant,
    required double totalIncome,
    required double expense,
    required double allowance,
    required double netIncome,
    required double tax,
    required double effectiveRate,
    required int taxYear,
  }) async {
    final pdf = pw.Document();
    
    // Load Thai-compatible font
    final font = await PdfGoogleFonts.promptRegular();
    final fontBold = await PdfGoogleFonts.promptBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Center(
                  child: pw.Text(
                    'สรุปการคำนวณภาษีเงินได้บุคคลธรรมดา',
                    style: pw.TextStyle(font: fontBold, fontSize: 20),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'ปีภาษี $taxYear',
                    style: pw.TextStyle(font: font, fontSize: 16),
                  ),
                ),
                pw.SizedBox(height: 30),
                
                // Tax Result Box
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'ภาษีที่ต้องจ่าย',
                        style: pw.TextStyle(font: font, fontSize: 14),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        '฿${_formatNumber(tax.round())}',
                        style: pw.TextStyle(font: fontBold, fontSize: 36),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'คิดเป็น ${effectiveRate.toStringAsFixed(2)}% ของรายได้',
                        style: pw.TextStyle(font: font, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),
                
                // Income Section
                pw.Text(
                  '💰 รายได้',
                  style: pw.TextStyle(font: fontBold, fontSize: 14),
                ),
                pw.SizedBox(height: 8),
                _buildRow(font, 'เงินเดือน (รวมโบนัส)', salary),
                _buildRow(font, 'รายได้จากฟรีแลนซ์', freelance),
                _buildRow(font, 'รายได้จากขายของ', merchant),
                pw.Divider(),
                _buildRow(fontBold, 'รวมรายได้ทั้งปี', totalIncome),
                pw.SizedBox(height: 20),
                
                // Deductions Section
                pw.Text(
                  '📉 ค่าใช้จ่ายและค่าลดหย่อน',
                  style: pw.TextStyle(font: fontBold, fontSize: 14),
                ),
                pw.SizedBox(height: 8),
                _buildRow(font, 'หักค่าใช้จ่าย', expense),
                _buildRow(font, 'หักค่าลดหย่อน', allowance),
                pw.Divider(),
                _buildRow(fontBold, 'เงินได้สุทธิ', netIncome),
                pw.SizedBox(height: 30),
                
                // Formula
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  color: PdfColors.grey100,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'สูตรการคำนวณ:',
                        style: pw.TextStyle(font: fontBold, fontSize: 12),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'เงินได้สุทธิ = รายได้ - ค่าใช้จ่าย - ค่าลดหย่อน',
                        style: pw.TextStyle(font: font, fontSize: 11),
                      ),
                      pw.Text(
                        'ภาษี = เงินได้สุทธิ × อัตราภาษีตามขั้นบันได',
                        style: pw.TextStyle(font: font, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                
                pw.Spacer(),
                
                // Footer
                pw.Center(
                  child: pw.Text(
                    'สร้างโดย แอป "ภาษีเรื่องง่าย"',
                    style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey600),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'วันที่สร้าง: ${DateTime.now().toString().substring(0, 16)}',
                    style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey600),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Generate PDF from saved history
  static Future<Uint8List> generateFromHistory(CalculationHistory history) async {
    return generateTaxSummaryPdf(
      salary: history.salary,
      freelance: history.freelance,
      merchant: history.merchant,
      totalIncome: history.totalIncome,
      expense: history.totalExpense,
      allowance: history.totalAllowance,
      netIncome: history.netIncome,
      tax: history.taxAmount,
      effectiveRate: history.effectiveRate,
      taxYear: history.taxYear,
    );
  }

  /// Print the PDF directly
  static Future<void> printPdf(Uint8List pdfData) async {
    await Printing.layoutPdf(onLayout: (_) => pdfData);
  }

  /// Share the PDF
  static Future<void> sharePdf(Uint8List pdfData, {String? filename}) async {
    await Printing.sharePdf(
      bytes: pdfData,
      filename: filename ?? 'tax_summary_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  static pw.Widget _buildRow(pw.Font font, String label, double value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: font, fontSize: 12)),
          pw.Text('฿${_formatNumber(value.round())}', 
            style: pw.TextStyle(font: font, fontSize: 12)),
        ],
      ),
    );
  }

  static String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
