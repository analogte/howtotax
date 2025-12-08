import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/calculation_history.dart';
import '../services/database_helper.dart';
import '../services/pdf_export_service.dart';
import '../services/share_service.dart';

/// History screen to view and compare past calculations
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<CalculationHistory> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final history = await DatabaseHelper.instance.getAllHistory();
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteHistory(CalculationHistory item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบประวัติ?'),
        content: Text('ต้องการลบประวัติการคำนวณ "${item.label ?? 'ปี ${item.taxYear}'}" หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirmed == true && item.id != null) {
      await DatabaseHelper.instance.deleteHistory(item.id!);
      await _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ลบประวัติเรียบร้อย')),
        );
      }
    }
  }

  Future<void> _exportPdf(CalculationHistory item) async {
    try {
      final pdfBytes = await PdfExportService.generateFromHistory(item);
      await PdfExportService.sharePdf(
        pdfBytes,
        filename: 'tax_${item.taxYear}_${item.id}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
        );
      }
    }
  }

  Future<void> _shareResult(CalculationHistory item) async {
    await ShareService.shareText(
      totalIncome: item.totalIncome,
      expense: item.totalExpense,
      allowance: item.totalAllowance,
      netIncome: item.netIncome,
      tax: item.taxAmount,
      effectiveRate: item.effectiveRate,
      taxYear: item.taxYear,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ประวัติการคำนวณ'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _confirmDeleteAll,
              tooltip: 'ลบทั้งหมด',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_outlined,
              size: 80,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              'ยังไม่มีประวัติการคำนวณ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'เมื่อคุณบันทึกผลการคำนวณ\nจะแสดงที่นี่',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    // Group by year
    final grouped = <int, List<CalculationHistory>>{};
    for (var item in _history) {
      grouped.putIfAbsent(item.taxYear, () => []).add(item);
    }

    final years = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final items = grouped[year]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'ปีภาษี $year',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),
            ...items.map((item) => _HistoryItemCard(
                  item: item,
                  onDelete: () => _deleteHistory(item),
                  onExportPdf: () => _exportPdf(item),
                  onShare: () => _shareResult(item),
                )),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบประวัติทั้งหมด?'),
        content: const Text('ต้องการลบประวัติการคำนวณทั้งหมดหรือไม่? การกระทำนี้ไม่สามารถย้อนกลับได้'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('ลบทั้งหมด'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deleteAllHistory();
      await _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ลบประวัติทั้งหมดเรียบร้อย')),
        );
      }
    }
  }
}

class _HistoryItemCard extends StatelessWidget {
  final CalculationHistory item;
  final VoidCallback onDelete;
  final VoidCallback onExportPdf;
  final VoidCallback onShare;

  const _HistoryItemCard({
    required this.item,
    required this.onDelete,
    required this.onExportPdf,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.label != null) ...[
                        Text(
                          item.label!,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        _formatDate(item.savedAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '฿${_formatNumber(item.taxAmount.round())}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.taxText,
                      ),
                    ),
                    Text(
                      '${item.effectiveRate.toStringAsFixed(1)}% ของรายได้',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Income breakdown
            Row(
              children: [
                _MiniStat('รายได้', item.totalIncome),
                _MiniStat('ค่าใช้จ่าย', item.totalExpense),
                _MiniStat('ลดหย่อน', item.totalAllowance),
              ],
            ),
            const Divider(height: 24),
            // Actions
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.picture_as_pdf_outlined, color: AppColors.expense),
                  onPressed: onExportPdf,
                  tooltip: 'Export PDF',
                ),
                IconButton(
                  icon: Icon(Icons.share_outlined, color: AppColors.income),
                  onPressed: onShare,
                  tooltip: 'แชร์',
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: onDelete,
                  tooltip: 'ลบ',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final thaiMonths = [
      '', 'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'
    ];
    return '${date.day} ${thaiMonths[date.month]} ${date.year + 543} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;

  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          Text(
            '฿${_formatShort(value)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatShort(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.round().toString();
  }
}
