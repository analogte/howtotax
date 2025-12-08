import 'package:flutter/material.dart';
import '../models/tax_bracket.dart';
import '../theme/app_theme.dart';

/// Tax bracket staircase chart visualization (D3-like)
/// ดึงมาจาก howtotax_flutter และปรับปรุง
class TaxVisualizationChart extends StatelessWidget {
  final double netIncome;
  final double income;
  final double expense;
  final double allowance;
  final double tax;
  final bool showBrackets;
  final bool animate;

  const TaxVisualizationChart({
    super.key,
    required this.netIncome,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.tax,
    this.showBrackets = true,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _TaxBracketPainter(
              netIncome: netIncome,
              income: income,
              expense: expense,
              allowance: allowance,
              tax: tax,
              showBrackets: showBrackets,
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for the tax bracket visualization
class _TaxBracketPainter extends CustomPainter {
  final double netIncome;
  final double income;
  final double expense;
  final double allowance;
  final double tax;
  final bool showBrackets;

  _TaxBracketPainter({
    required this.netIncome,
    required this.income,
    required this.expense,
    required this.allowance,
    required this.tax,
    required this.showBrackets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = const EdgeInsets.only(left: 55, right: 16, top: 16, bottom: 40);
    final chartWidth = size.width - padding.left - padding.right;
    final chartHeight = size.height - padding.top - padding.bottom;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    // Scale for income (Y-axis)
    final maxScale = income > 0 ? income * 1.4 : 600000;
    double scaleY(double value) => (value / maxScale) * chartHeight;

    // Scale for tax rate (X-axis)
    double scaleX(double rate) => rate * chartWidth;

    canvas.save();
    canvas.translate(padding.left, size.height - padding.bottom);
    canvas.scale(1, -1); // Flip Y-axis

    // Draw tax bracket stairs (background)
    if (showBrackets) {
      _drawTaxBrackets(canvas, scaleX, scaleY, chartWidth, chartHeight);
    }

    // Draw income breakdown bars
    _drawIncomeBar(canvas, scaleY, chartWidth);

    // Draw tax area (filled portion in brackets)
    if (showBrackets && netIncome > 0) {
      _drawTaxArea(canvas, scaleX, scaleY);
    }

    canvas.restore();

    // Draw axes
    _drawAxes(canvas, size, padding, scaleY, scaleX);

    // Draw legend
    _drawLegend(canvas, size);
  }

  void _drawTaxBrackets(Canvas canvas, double Function(double) scaleX,
      double Function(double) scaleY, double chartWidth, double chartHeight) {
    final brackets = ThaiTaxBrackets.brackets;

    final bracketPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.tax.withOpacity(0.3);

    final bracketFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.tax.withOpacity(0.06);

    for (final bracket in brackets) {
      if (bracket.maxIncome == double.infinity) continue;

      final x = scaleX(bracket.rate / 100);
      final y1 = scaleY(bracket.minIncome);
      final y2 = scaleY(bracket.maxIncome.clamp(0, 6000000));

      // Draw bracket rectangle
      final rect = Rect.fromLTRB(0, y1, x, y2);
      canvas.drawRect(rect, bracketFillPaint);
      canvas.drawRect(rect, bracketPaint);
    }

    // Draw staircase path
    final stairPath = Path();
    stairPath.moveTo(0, 0);
    for (final bracket in brackets) {
      if (bracket.maxIncome == double.infinity) continue;
      stairPath.lineTo(scaleX(bracket.rate / 100), scaleY(bracket.minIncome));
      stairPath.lineTo(scaleX(bracket.rate / 100), scaleY(bracket.maxIncome.clamp(0, 6000000)));
    }

    final stairPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = AppColors.tax;

    canvas.drawPath(stairPath, stairPaint);
  }

  void _drawIncomeBar(
      Canvas canvas, double Function(double) scaleY, double chartWidth) {
    final barWidth = chartWidth * 0.35;
    final barX = chartWidth * 0.55;

    // Draw income bar (full height)
    if (income > 0) {
      final incomePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.income.withOpacity(0.2);

      final incomeRect = Rect.fromLTWH(
        barX,
        0,
        barWidth,
        scaleY(income),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(incomeRect, const Radius.circular(6)),
        incomePaint,
      );

      // Border
      final incomeBorderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.income;
      canvas.drawRRect(
        RRect.fromRectAndRadius(incomeRect, const Radius.circular(6)),
        incomeBorderPaint,
      );
    }

    // Draw expense (blue) on top
    if (expense > 0) {
      final expensePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.expense;

      final expenseRect = Rect.fromLTWH(
        barX,
        scaleY(netIncome + allowance),
        barWidth,
        scaleY(expense),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(expenseRect, const Radius.circular(4)),
        expensePaint,
      );
    }

    // Draw allowance (green)
    if (allowance > 0) {
      final allowancePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.allowance;

      final allowanceRect = Rect.fromLTWH(
        barX,
        scaleY(netIncome),
        barWidth,
        scaleY(allowance),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(allowanceRect, const Radius.circular(4)),
        allowancePaint,
      );
    }

    // Draw net income label
    if (netIncome > 0) {
      final netIncomePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.incomeText;

      // Horizontal line at net income level
      canvas.drawLine(
        Offset(barX - 10, scaleY(netIncome)),
        Offset(barX + barWidth + 10, scaleY(netIncome)),
        netIncomePaint..strokeWidth = 1.5,
      );
    }
  }

  void _drawTaxArea(Canvas canvas, double Function(double) scaleX,
      double Function(double) scaleY) {
    final brackets = ThaiTaxBrackets.brackets;
    final taxPath = Path();
    taxPath.moveTo(0, 0);

    double remainingIncome = netIncome;
    for (final bracket in brackets) {
      if (remainingIncome <= 0) break;

      final bracketRange = bracket.maxIncome == double.infinity
          ? remainingIncome
          : bracket.maxIncome - bracket.minIncome;
      final incomeInBracket = remainingIncome.clamp(0.0, bracketRange);

      taxPath.lineTo(scaleX(bracket.rate / 100), scaleY(bracket.minIncome));
      taxPath.lineTo(
          scaleX(bracket.rate / 100), scaleY(bracket.minIncome + incomeInBracket));

      remainingIncome -= bracketRange;
    }

    taxPath.lineTo(0, scaleY(netIncome));
    taxPath.close();

    final taxFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.tax.withOpacity(0.5);

    canvas.drawPath(taxPath, taxFillPaint);
  }

  void _drawAxes(Canvas canvas, Size size, EdgeInsets padding,
      double Function(double) scaleY, double Function(double) scaleX) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Y-axis labels (income)
    final yLabels = [0, 150000, 300000, 500000, 750000, 1000000];
    for (final value in yLabels) {
      if (scaleY(value.toDouble()) > size.height - padding.bottom - padding.top) continue;

      final y = size.height - padding.bottom - scaleY(value.toDouble());
      textPainter.text = TextSpan(
        text: _formatNumber(value),
        style: TextStyle(color: AppColors.textSecondary, fontSize: 9),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(padding.left - textPainter.width - 6, y - 5));

      // Grid line
      final gridPaint = Paint()
        ..color = AppColors.textHint.withOpacity(0.2)
        ..strokeWidth = 0.5;
      canvas.drawLine(
        Offset(padding.left, y),
        Offset(size.width - padding.right, y),
        gridPaint,
      );
    }

    // X-axis labels (tax rate)
    if (showBrackets) {
      final xLabels = [0.0, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.35];
      for (final rate in xLabels) {
        final x = padding.left + scaleX(rate);
        if (x > size.width - padding.right) continue;

        textPainter.text = TextSpan(
          text: '${(rate * 100).toInt()}%',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 9),
        );
        textPainter.layout();
        textPainter.paint(
            canvas, Offset(x - textPainter.width / 2, size.height - padding.bottom + 6));
      }
    }

    // Axis title - Y
    textPainter.text = TextSpan(
      text: 'เงินได้ (บาท)',
      style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
    );
    textPainter.layout();
    canvas.save();
    canvas.translate(12, size.height / 2 + textPainter.width / 2);
    canvas.rotate(-3.14159 / 2);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();

    // Axis title - X
    if (showBrackets) {
      textPainter.text = TextSpan(
        text: 'อัตราภาษี',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(size.width / 2 - textPainter.width / 2, size.height - 12),
      );
    }
  }

  void _drawLegend(Canvas canvas, Size size) {
    final legendItems = [
      ('รายได้', AppColors.income),
      ('ค่าใช้จ่าย', AppColors.expense),
      ('ลดหย่อน', AppColors.allowance),
      ('ภาษี', AppColors.tax),
    ];

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    double x = 60;
    for (final (label, color) in legendItems) {
      // Color box
      final boxPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 4, 10, 10),
          const Radius.circular(2),
        ),
        boxPaint,
      );

      // Label
      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(color: AppColors.textSecondary, fontSize: 9),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + 14, 3));

      x += textPainter.width + 28;
    }
  }

  String _formatNumber(int value) {
    if (value >= 1000000) {
      return '${value ~/ 1000000}M';
    } else if (value >= 1000) {
      return '${value ~/ 1000}K';
    }
    return value.toString();
  }

  @override
  bool shouldRepaint(covariant _TaxBracketPainter oldDelegate) {
    return oldDelegate.netIncome != netIncome ||
        oldDelegate.income != income ||
        oldDelegate.expense != expense ||
        oldDelegate.allowance != allowance ||
        oldDelegate.tax != tax ||
        oldDelegate.showBrackets != showBrackets;
  }
}
